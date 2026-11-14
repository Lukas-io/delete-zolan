import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/services/payment/payment_service.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_directory.dart';
import 'package:zolan/model/payment/payment_preview.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/payment/payment_result.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';

class PaymentController extends GetxController {
  PaymentController(this._service);

  static const Duration _typingPause = Duration(milliseconds: 350);
  static const int _lookupDigits = 10;

  final PaymentService _service;

  final Rx<PaymentChannel> channel = PaymentChannel.bank.obs;
  final Rx<LoadState> recipientsState = LoadState.idle.obs;
  final RxList<Beneficiary> recipients = <Beneficiary>[].obs;
  final RxString query = ''.obs;
  final Rxn<Currency> recipientCurrency = Rxn<Currency>();
  final Rxn<Beneficiary> selected = Rxn<Beneficiary>();

  final Rx<PayoutCurrency> payout = PayoutCurrency.cny.obs;
  final Rxn<String> bank = Rxn<String>();
  final Rxn<String> accountType = Rxn<String>();
  final RxString accountNumber = ''.obs;
  final RxString accountName = ''.obs;
  final RxString accountId = ''.obs;
  final RxBool savesRecipient = true.obs;
  final RxBool isResolvingName = false.obs;
  final RxBool isReadingQr = false.obs;

  final RxList<Wallet> wallets = <Wallet>[].obs;
  final Rx<Currency> sendCurrency = Currency.ngn.obs;
  final RxString amountText = ''.obs;
  final RxDouble fee = 0.0.obs;
  final RxBool isEstimating = false.obs;
  final Rxn<PaymentPreview> preview = Rxn<PaymentPreview>();

  final RxString description = ''.obs;
  final RxBool isSubmitting = false.obs;
  final Rxn<TransactionRecord> record = Rxn<TransactionRecord>();
  final RxnString failureMessage = RxnString();
  final RxBool isProcessing = false.obs;

  Future<PaymentResult>? _submission;
  String? _previewFor;
  Timer? _feeTimer;
  Timer? _lookupTimer;
  int _feeTicket = 0;
  int _lookupTicket = 0;

  bool get isBank => channel.value == PaymentChannel.bank;

  bool get hasRecipientCurrencyFilter => channel.value == PaymentChannel.alipay && recipientCurrencies.length > 1;

  List<Currency> get recipientCurrencies {
    final present = {for (final item in recipients) item.currency};
    return [for (final currency in Currency.values) if (present.contains(currency)) currency];
  }

  Currency? get activeRecipientCurrency {
    final picked = recipientCurrency.value;
    return hasRecipientCurrencyFilter && recipientCurrencies.contains(picked) ? picked : null;
  }

  void pickRecipientCurrency(Currency? next) => recipientCurrency.value = next;

  List<Beneficiary> get filteredRecipients {
    final needle = query.value.trim().toLowerCase();
    final currency = activeRecipientCurrency;
    return [
      for (final item in recipients)
        if ((currency == null || item.currency == currency) &&
            (needle.isEmpty || item.name.toLowerCase().contains(needle) || item.identifier.contains(needle)))
          item,
    ];
  }

  List<String> get banks => PaymentDirectory.banksIn(payout.value);

  PaymentRecipient get recipient {
    final saved = selected.value;
    if (saved != null) return PaymentRecipient.fromBeneficiary(saved);
    return PaymentRecipient(
      channel: channel.value,
      name: accountName.value.trim(),
      identifier: isBank ? accountNumber.value.trim() : accountId.value.trim(),
      payout: payout.value,
      bankName: bank.value,
      accountType: accountType.value,
    );
  }

  bool get canContinueDetails {
    if (accountName.value.trim().isEmpty) return false;
    if (!isBank) return accountId.value.trim().isNotEmpty;
    return bank.value != null &&
        accountType.value != null &&
        accountNumber.value.trim().length >= _lookupDigits;
  }

  Money get sendMoney => Money.tryParse(amountText.value, sendCurrency.value) ?? Money.zero(sendCurrency.value);

  double get amount => sendMoney.amount;

  Wallet? get sendWallet {
    for (final wallet in wallets) {
      if (wallet.currency == sendCurrency.value) return wallet;
    }
    return null;
  }

  Money get balance => sendWallet?.balance ?? Money.zero(sendCurrency.value);

  double get unitsPerPayout => payout.value.unitsOf(sendCurrency.value);

  double get receiveAmount => amount / unitsPerPayout;

  bool get isInsufficient {
    final send = sendMoney;
    if (!send.isPositive) return false;
    return send + Money(fee.value, send.currency) > balance;
  }

  bool get canContinueAmount => amount > 0 && !isInsufficient && !isEstimating.value && preview.value != null;

  void start(PaymentChannel next) {
    _cancelTimers();
    channel.value = next;
    recipients.clear();
    recipientsState.value = LoadState.idle;
    query.value = '';
    recipientCurrency.value = null;
    selected.value = null;
    payout.value = next == PaymentChannel.bank
        ? PayoutCurrency.ngn
        : PayoutCurrency.cny;
    _clearRecipientFields();
    sendCurrency.value = Currency.ngn;
    amountText.value = '';
    fee.value = 0;
    isEstimating.value = false;
    preview.value = null;
    _previewFor = null;
    description.value = '';
    isSubmitting.value = false;
    isProcessing.value = false;
    record.value = null;
    failureMessage.value = null;
    loadRecipients();
    loadWallets();
  }

  Future<void> loadRecipients() async {
    recipientsState.value = LoadState.loading;
    try {
      recipients.assignAll(await _service.recipients(channel.value));
      recipientsState.value = LoadState.loaded;
    } on Object {
      recipientsState.value = LoadState.failed;
    }
  }

  Future<void> loadWallets() async {
    try {
      wallets.assignAll(await _service.sendableWallets());
    } on Object {
      return;
    }
  }

  void pickRecipient(Beneficiary beneficiary) {
    if (selected.value?.id != beneficiary.id) _resetAmountEntry();
    selected.value = beneficiary;
    payout.value = PayoutCurrency.fromCountry(beneficiary.country);
  }

  void startNewRecipient() {
    _resetAmountEntry();
    selected.value = null;
    _clearRecipientFields();
  }

  Future<void> removeRecipient(Beneficiary beneficiary) async {
    recipients.removeWhere((item) => item.id == beneficiary.id);
    try {
      await _service.removeRecipient(beneficiary.id);
    } on Object {
      await loadRecipients();
    }
  }

  void choosePayout(PayoutCurrency next) {
    if (next == payout.value) return;
    payout.value = next;
    bank.value = null;
    _cancelLookup();
  }

  void chooseBank(String name) {
    bank.value = name;
    _scheduleLookup();
  }

  void chooseAccountType(String name) => accountType.value = name;

  void setAccountNumber(String value) {
    accountNumber.value = value;
    _scheduleLookup();
  }

  void setAccountName(String value) => accountName.value = value;

  void setAccountId(String value) => accountId.value = value;

  void setSavesRecipient(bool value) => savesRecipient.value = value;

  Future<void> readQrCode() async {
    if (isReadingQr.value) return;
    isReadingQr.value = true;
    try {
      final code = await _service.readQrCode();
      accountId.value = code.id;
      accountName.value = code.name;
    } finally {
      isReadingQr.value = false;
    }
  }

  void setAmountText(String value) {
    amountText.value = value;
    preview.value = null;
    _scheduleFee();
  }

  void chooseSendCurrency(Currency currency) {
    if (currency == sendCurrency.value) return;
    sendCurrency.value = currency;
    amountText.value = '';
    fee.value = 0;
    isEstimating.value = false;
    preview.value = null;
    _feeTimer?.cancel();
    _feeTicket++;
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
      final check = await _approvedPreview();
      final approved = check.preview;
      if (approved == null) return _settle(check.refusal!);
      final result = await _service.submit(
        preview: approved,
        auth: auth,
        recipient: recipient,
        savesRecipient: savesRecipient.value,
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
    failureMessage.value = _failureText(result);
    if (result.isApproved) loadWallets();
    return result;
  }

  String? _failureText(PaymentResult result) {
    final wait = result.retryAfter;
    if (result.status == PaymentStatus.rateLimited && wait != null) return StepUpCopy.rateLimited(wait.inSeconds);
    return result.message;
  }

  Future<({PaymentPreview? preview, PaymentResult? refusal})> _approvedPreview() async {
    final held = preview.value;
    final key = _previewKey();
    if (held != null && !held.isExpired && _previewFor == key) return _guarded(held);
    try {
      final fresh = await _service.preview(recipient: recipient, amount: sendMoney);
      preview.value = fresh;
      _previewFor = key;
      fee.value = fresh.fee.amount;
      if (held == null || !held.sameTerms(fresh)) {
        return (preview: null, refusal: const PaymentResult.failed(StepUpCopy.previewChanged));
      }
      return _guarded(fresh);
    } on ZlApiException catch (error) {
      return (preview: null, refusal: PaymentResult.failed(error.message));
    }
  }

  ({PaymentPreview? preview, PaymentResult? refusal}) _guarded(PaymentPreview approved) {
    if (!approved.isPayeeMatch) {
      return (preview: null, refusal: const PaymentResult.failed(StepUpCopy.payeeNotVerified));
    }
    if (approved.hasBlockingNotice) {
      return (preview: null, refusal: const PaymentResult.failed(StepUpCopy.noticeBlocking));
    }
    return (preview: approved, refusal: null);
  }

  String _previewKey() {
    final send = sendMoney;
    final target = recipient;
    return [channel.value.code, target.identifier, target.name, send.currency.code, send.minor].join('|');
  }

  void _resetAmountEntry() {
    _feeTimer?.cancel();
    _feeTicket++;
    amountText.value = '';
    fee.value = 0;
    isEstimating.value = false;
    preview.value = null;
    _previewFor = null;
    description.value = '';
  }

  void _clearRecipientFields() {
    bank.value = null;
    accountType.value = null;
    accountNumber.value = '';
    accountName.value = '';
    accountId.value = '';
    savesRecipient.value = true;
    isResolvingName.value = false;
    isReadingQr.value = false;
  }

  void _scheduleFee() {
    _feeTimer?.cancel();
    if (amount <= 0) {
      fee.value = 0;
      isEstimating.value = false;
      return;
    }
    isEstimating.value = true;
    _feeTimer = Timer(_typingPause, _refreshPreview);
  }

  Future<void> _refreshPreview() async {
    final ticket = ++_feeTicket;
    final key = _previewKey();
    try {
      final next = await _service.preview(recipient: recipient, amount: sendMoney);
      if (ticket != _feeTicket) return;
      preview.value = next;
      _previewFor = key;
      fee.value = next.fee.amount;
    } on ZlApiException catch (error) {
      if (ticket != _feeTicket) return;
      preview.value = null;
      fee.value = 0;
      if (!error.code.endsSession) ZlToast.error(error.message);
    } on Object {
      if (ticket != _feeTicket) return;
    }
    isEstimating.value = false;
  }

  void _scheduleLookup() {
    _lookupTimer?.cancel();
    final isReady =
        isBank &&
        bank.value != null &&
        accountNumber.value.trim().length >= _lookupDigits;
    if (!isReady) {
      _lookupTicket++;
      isResolvingName.value = false;
      return;
    }
    isResolvingName.value = true;
    _lookupTimer = Timer(_typingPause, _lookupName);
  }

  Future<void> _lookupName() async {
    final ticket = ++_lookupTicket;
    try {
      final name = await _service.lookupAccountName(
        payout: payout.value,
        accountNumber: accountNumber.value.trim(),
        bankName: bank.value,
      );
      if (ticket != _lookupTicket) return;
      accountName.value = name;
    } on Object {
      if (ticket != _lookupTicket) return;
    }
    isResolvingName.value = false;
  }

  void _cancelLookup() {
    _lookupTimer?.cancel();
    _lookupTicket++;
    isResolvingName.value = false;
  }

  void _cancelTimers() {
    _feeTimer?.cancel();
    _feeTicket++;
    _cancelLookup();
  }

  @override
  void onClose() {
    _cancelTimers();
    super.onClose();
  }
}
