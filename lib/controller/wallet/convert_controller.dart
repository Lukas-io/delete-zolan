import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/zl_stale_guard.dart';
import 'package:zolan/controller/common/zl_amount_errors.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/core/services/zl_money_settlement.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money_flow_outcome.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/quote.dart';

class ConvertController extends GetxController with ZlNotices, ZlAmountErrors {
  ConvertController(this._repository, this._wallets, this._intent, Currency initial)
    : from = initial.obs,
      to = Currency.fromCode(initial.defaultConvertCode).obs;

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

  bool get isInsufficient => quote.value?.isSufficient == false;

  bool get hasQuote => quote.value != null;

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
    clearAmountError();
    if (!money.isPositive) {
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
      _expiry.debounce(fresh.remaining, _fetchQuote);
    } on ZlApiException catch (error) {
      if (!_quotes.isStale(ticket)) failAmount(error);
    } on Object {
      if (!_quotes.isStale(ticket)) notify(ZlNoticeKind.quoteFailed);
    }
    if (!_quotes.isStale(ticket)) isQuoting.value = false;
  }

  Future<MoneyFlowOutcome> convert({TransactionAuth? auth}) async {
    final held = quote.value;
    if (!canConvert || held == null) return MoneyFlowOutcome.failed;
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

  Future<MoneyFlowOutcome> _settle(ZlMoneyOutcome outcome) {
    return ZlMoneySettlement.settle(
      outcome,
      onApproved: (record) async {
        result.value = record;
        await _wallets.load(isQuiet: true);
      },
      onPending: () => isProcessing.value = true,
      onStepUpUnavailable: () {
        notify(ZlNoticeKind.stepUpMethodUnavailable);
        _requote();
      },
      onFailure: (error) {
        _requote();
        if (!error.code.endsSession) failAmount(error);
      },
    );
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
