import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/quote.dart';

enum ConvertOutcome { done, processing, wrongPin, needsStepUp, failed }

class ConvertController extends GetxController {
  ConvertController(this._repository, this._wallets, this._intent);

  static const Duration quoteDelay = Duration(milliseconds: 300);

  final WalletRepository _repository;
  final WalletController _wallets;
  final ZlMoneyIntent _intent;

  final Rx<Currency> from = Currency.ngn.obs;
  final Rx<Currency> to = Currency.usd.obs;
  final RxString amountText = ''.obs;
  final Rxn<ConversionQuote> quote = Rxn<ConversionQuote>();
  final RxBool isConverting = false.obs;
  final RxBool isQuoting = false.obs;
  final RxBool isProcessing = false.obs;
  final RxnString failureMessage = RxnString();
  final Rxn<TransactionRecord> result = Rxn<TransactionRecord>();

  Timer? _debounce;
  Timer? _expiry;
  int _ticket = 0;

  Money get money => Money.tryParse(amountText.value, from.value) ?? Money.zero(from.value);

  double get amount => money.amount;

  Money get balance => _wallets.walletOf(from.value).balance;

  bool get isInsufficient => money > balance;

  bool get hasQuote => quote.value != null && quote.value!.from == money;

  bool get canConvert => amount > 0 && !isInsufficient && hasQuote && !isConverting.value;

  @override
  void onClose() {
    _cancelTimers();
    super.onClose();
  }

  void prepare(Currency initial) {
    _cancelTimers();
    _ticket++;
    from.value = initial;
    to.value = initial == Currency.usd ? Currency.ngn : Currency.usd;
    amountText.value = '';
    quote.value = null;
    result.value = null;
    isConverting.value = false;
    isQuoting.value = false;
    isProcessing.value = false;
    failureMessage.value = null;
    if (_wallets.wallets.isEmpty) _wallets.load(isQuiet: true);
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
    _cancelTimers();
    _ticket++;
    quote.value = null;
    if (!money.isPositive || isInsufficient) {
      isQuoting.value = false;
      return;
    }
    isQuoting.value = true;
    _debounce = Timer(quoteDelay, _fetchQuote);
  }

  Future<void> _fetchQuote() async {
    final ticket = ++_ticket;
    final wanted = money;
    try {
      final fresh = await _repository.getQuote(amount: wanted, to: to.value);
      if (ticket != _ticket) return;
      quote.value = fresh;
      _expiry = Timer(fresh.remaining, _fetchQuote);
    } catch (_) {
      if (ticket == _ticket) ZlToast.error(WalletCopy.quoteFailed);
    }
    if (ticket == _ticket) isQuoting.value = false;
  }

  Future<ConvertOutcome> convert({TransactionAuth? auth}) async {
    final held = quote.value;
    if (!canConvert || held == null) return ConvertOutcome.failed;
    isConverting.value = true;
    failureMessage.value = null;
    try {
      final outcome = await _intent.run(
        kind: ZlMoneyKind.conversion,
        previewId: held.id,
        fingerprint: _fingerprint(held),
        send: (key) => _repository.convert(quoteId: held.id, idempotencyKey: key, auth: auth),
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
        failureMessage.value = StepUpCopy.pinIncorrect;
        return ConvertOutcome.wrongPin;
      case ZlErrorCode.stepUpRequired:
        final methods = error.details['methods'];
        if (methods is List && !ZlStepUp.canSatisfy(methods)) {
          ZlToast.error(StepUpCopy.methodUnavailable);
          _requote();
          return ConvertOutcome.failed;
        }
        return ConvertOutcome.needsStepUp;
      default:
        failureMessage.value = error.message;
        if (!error.code.endsSession) ZlToast.error(error.message.isEmpty ? WalletCopy.conversionFailed : error.message);
        _requote();
        return ConvertOutcome.failed;
    }
  }

  String _fingerprint(ConversionQuote held) {
    return ['conversion', held.id, held.from.currency.code, held.from.minor, held.to.currency.code, held.to.minor].join('|');
  }

  void _cancelTimers() {
    _debounce?.cancel();
    _expiry?.cancel();
  }
}
