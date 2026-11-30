import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/controller/payment/payment_recipients_controller.dart';
import 'package:zolan/controller/payment/recipient_form_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/services/payment/payment_preview_check.dart';
import 'package:zolan/core/services/payment/payment_service.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_preview.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/payment/payment_result.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';

class PaymentController extends GetxController with ZlNotices {
  PaymentController(this._service, this._recipients, this._form, this._wallets);

  static const Duration _typingPause = Duration(milliseconds: 350);

  final PaymentService _service;
  final PaymentRecipientsController _recipients;
  final RecipientFormController _form;
  final WalletController _wallets;
  final ZlStaleGuard _previews = ZlStaleGuard();

  final Rx<Currency> sendCurrency = Currency.ngn.obs;
  final RxString amountText = ''.obs;
  final RxDouble fee = 0.0.obs;
  final RxBool isEstimating = false.obs;
  final Rxn<PaymentPreview> preview = Rxn<PaymentPreview>();
  final RxString description = ''.obs;
  final RxBool isSubmitting = false.obs;
  final RxBool isProcessing = false.obs;
  final Rxn<TransactionRecord> record = Rxn<TransactionRecord>();
  final Rxn<PaymentResult> failure = Rxn<PaymentResult>();
  final RxnString previewError = RxnString();

  Future<PaymentResult>? _submission;
  String? _previewFor;

  PaymentChannel get channel => _form.channel;

  PaymentRecipient get recipient {
    final saved = _recipients.selected.value;
    return saved == null ? _form.recipient : PaymentRecipient.fromBeneficiary(saved);
  }

  PayoutCurrency get payout => recipient.payout;

  List<Wallet> get wallets => [
    for (final wallet in _wallets.wallets)
      if (wallet.currency.isFiat) wallet,
  ];

  Money get sendMoney => Money.tryParse(amountText.value, sendCurrency.value) ?? Money.zero(sendCurrency.value);

  double get amount => sendMoney.amount;

  Money get balance => _wallets.walletOf(sendCurrency.value).balance;

  double? get unitsPerPayout => preview.value?.rate;

  double get receiveAmount => preview.value?.receive ?? 0;

  bool get isInsufficient {
    final send = sendMoney;
    if (!send.isPositive) return false;
    return send + Money(fee.value, send.currency) > balance;
  }

  bool get canContinueAmount => amount > 0 && !isInsufficient && !isEstimating.value && preview.value != null;

  @override
  void onReady() {
    super.onReady();
    if (_wallets.wallets.isEmpty) _wallets.load(isQuiet: true);
  }

  void pickRecipient(Beneficiary beneficiary) {
    if (_recipients.selected.value?.id != beneficiary.id) _resetAmountEntry();
    _recipients.select(beneficiary);
    _form.payout.value = PayoutCurrency.fromCountry(beneficiary.country);
  }

  void startNewRecipient() {
    _resetAmountEntry();
    _recipients.select(null);
    _form.clear();
  }

  void setAmountText(String value) {
    amountText.value = value;
    preview.value = null;
    _scheduleFee();
  }

  void chooseSendCurrency(Currency currency) {
    if (currency == sendCurrency.value) return;
    sendCurrency.value = currency;
    _resetAmountEntry(keepsDescription: true);
  }

  void setDescription(String value) => description.value = value;

  Future<PaymentResult> submit(TransactionAuth auth) {
    final running = _submission;
    if (running != null) return running;
    final started = _submit(auth);
    _submission = started;
    return started.whenComplete(() => _submission = null);
  }

  Future<PaymentResult> _submit(TransactionAuth auth) async {
    isSubmitting.value = true;
    isProcessing.value = false;
    try {
      final refusal = await _refusal();
      final approved = preview.value;
      if (refusal != null || approved == null) {
        return _settle(refusal ?? const PaymentResult.failed(PaymentFailure.previewChanged));
      }
      final result = await _service.submit(
        preview: approved,
        auth: auth,
        recipient: recipient,
        savesRecipient: _form.savesRecipient.value,
        note: description.value,
      );
      return _settle(result);
    } finally {
      isSubmitting.value = false;
    }
  }

  PaymentResult _settle(PaymentResult result) {
    record.value = result.record;
    isProcessing.value = result.isPending;
    failure.value = result.failure == null ? null : result;
    return result;
  }

  Future<PaymentResult?> _refusal() async {
    final held = preview.value;
    final key = _previewKey();
    if (held == null || held.isExpired || _previewFor != key) {
      try {
        final fresh = await _service.preview(recipient: recipient, amount: sendMoney);
        preview.value = fresh;
        _previewFor = key;
        fee.value = fresh.fee.amount;
        if (held == null || !held.sameTerms(fresh)) return const PaymentResult.failed(PaymentFailure.previewChanged);
      } on ZlApiException catch (error) {
        return PaymentResult.failed(PaymentFailure.server, detail: error.message);
      }
    }
    final current = preview.value;
    return current == null ? null : PaymentPreviewCheck.refusalFor(current);
  }

  String _previewKey() {
    final send = sendMoney;
    final target = recipient;
    return [channel.code, target.identifier, target.name, send.currency.code, send.minor].join('|');
  }

  void _resetAmountEntry({bool keepsDescription = false}) {
    _previews.cancel();
    amountText.value = '';
    fee.value = 0;
    isEstimating.value = false;
    preview.value = null;
    _previewFor = null;
    if (!keepsDescription) description.value = '';
  }

  void _scheduleFee() {
    _previews.cancel();
    if (amount <= 0) {
      fee.value = 0;
      isEstimating.value = false;
      return;
    }
    isEstimating.value = true;
    _previews.debounce(_typingPause, _refreshPreview);
  }

  Future<void> _refreshPreview() async {
    final ticket = _previews.begin();
    final key = _previewKey();
    try {
      final next = await _service.preview(recipient: recipient, amount: sendMoney);
      if (_previews.isStale(ticket)) return;
      preview.value = next;
      _previewFor = key;
      fee.value = next.fee.amount;
    } on ZlApiException catch (error) {
      if (_previews.isStale(ticket)) return;
      preview.value = null;
      fee.value = 0;
      if (!error.code.endsSession) notifyFailure(error);
    } on Object catch (error) {
      if (_previews.isStale(ticket)) return;
      previewError.value = error.toString();
    }
    isEstimating.value = false;
  }

  @override
  void onClose() {
    _previews.cancel();
    super.onClose();
  }
}
