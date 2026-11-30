import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/quote.dart';

enum ConvertOutcome { done, processing, wrongPin, needsStepUp, failed }

class ConvertController extends GetxController with ZlNotices {
  ConvertController(this._repository, this._wallets, this._intent, Currency initial)
    : from = initial.obs,
      to = (initial == Currency.usd ? Currency.ngn : Currency.usd).obs;

  static const Duration quoteDelay = Duration(milliseconds: 300);

  final WalletRepository _repository;
  final WalletController _wallets;
  final ZlMoneyIntent _intent;

  final Rx<Currency> from;
  final Rx<Currency> to;
  final RxString amountText = ''.obs;
  final Rxn<ConversionQuote> quote = Rxn<ConversionQuote>();
  final RxBool isConverting = false.obs;
  final RxBool isQuoting = false.obs;
  final RxBool isProcessing = false.obs;
  final Rxn<TransactionRecord> result = Rxn<TransactionRecord>();

  final ZlStaleGuard _quotes = ZlStaleGuard();
  final ZlStaleGuard _expiry = ZlStaleGuard();

  Money get money => Money.tryParse(amountText.value, from.value) ?? Money.zero(from.value);

  double get amount => money.amount;

  Money get balance => _wallets.walletOf(from.value).balance;

  bool get isInsufficient => money > balance;

  bool get hasQuote => quote.value != null && quote.value!.fromAmount == money;

  bool get canConvert => amount > 0 && !isInsufficient && hasQuote && !isConverting.value;

  @override
  void onReady() {
    super.onReady();
    if (_wallets.wallets.isEmpty) _wallets.load(isQuiet: true);
  }

  @override
  void onClose() {
    _quotes.cancel();
    _expiry.cancel();
    super.onClose();
  }

  void setAmountText(String value) {
    amountText.value = value;
    _requote();
  }

  void setFrom(Currency next) {
    if (next == from.value) return;
    if (next == to.value) to.value = from.value;
    from.value = next;
    _requote();
  }

  void setTo(Currency next) {
    if (next == to.value) return;
    if (next == from.value) from.value = to.value;
    to.value = next;
    _requote();
  }

  void _requote() {
    _quotes.cancel();
    _expiry.cancel();
    quote.value = null;
    if (!money.isPositive || isInsufficient) {
      isQuoting.value = false;
      return;
    }
    isQuoting.value = true;
    _quotes.debounce(quoteDelay, _fetchQuote);
  }

  Future<void> _fetchQuote() async {
    final ticket = _quotes.begin();
    final wanted = money;
    try {
      final fresh = await _repository.getQuote(amount: wanted, to: to.value);
      if (_quotes.isStale(ticket)) return;
      quote.value = fresh;
      // TODO(design) M5: design shows a 60 second timer, the server quote lives 30 minutes (BACKEND-MAP M5), the screen shows the server expiry
      _expiry.debounce(fresh.remaining, _fetchQuote);
    } on Object {
      if (!_quotes.isStale(ticket)) notify(ZlNoticeKind.quoteFailed);
    }
    if (!_quotes.isStale(ticket)) isQuoting.value = false;
  }

  Future<ConvertOutcome> convert({TransactionAuth? auth}) async {
    final held = quote.value;
    if (!canConvert || held == null) return ConvertOutcome.failed;
    isConverting.value = true;
    try {
      final outcome = await _intent.run(
        kind: ZlMoneyKind.conversion,
        previewId: held.quoteId,
        fingerprint: _fingerprint(held),
        send: (key) => _repository.convert(quoteId: held.quoteId, idempotencyKey: key, auth: auth),
      );
      return await _settle(outcome);
    } finally {
      isConverting.value = false;
    }
  }

  Future<ConvertOutcome> _settle(ZlMoneyOutcome outcome) async {
    switch (outcome) {
      case ZlMoneyApproved(:final record):
        result.value = record;
        await _wallets.load(isQuiet: true);
        return ConvertOutcome.done;
      case ZlMoneyPending():
        isProcessing.value = true;
        return ConvertOutcome.processing;
      case ZlMoneyRejected(:final error):
        return _reject(error);
    }
  }

  ConvertOutcome _reject(ZlApiException error) {
    switch (error.code) {
      case ZlErrorCode.pinIncorrect:
        return ConvertOutcome.wrongPin;
      case ZlErrorCode.stepUpRequired:
        final methods = error.details['methods'];
        if (methods is List && !ZlStepUp.canSatisfy(methods)) {
          notify(ZlNoticeKind.stepUpMethodUnavailable);
          _requote();
          return ConvertOutcome.failed;
        }
        return ConvertOutcome.needsStepUp;
      default:
        if (!error.code.endsSession) notify(ZlNoticeKind.conversionFailed, detail: error.message);
        _requote();
        return ConvertOutcome.failed;
    }
  }

  String _fingerprint(ConversionQuote held) {
    return [
      'conversion',
      held.quoteId,
      held.from.code,
      held.fromAmount.minor,
      held.to.code,
      held.toAmount.minor,
    ].join('|');
  }
}
