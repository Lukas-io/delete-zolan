import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/controller/home/home_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/services/payment/payment_service.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_directory.dart';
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

  final RxString description = ''.obs;
  final RxBool isSubmitting = false.obs;
  final Rxn<TransactionRecord> record = Rxn<TransactionRecord>();
  final RxnString failureMessage = RxnString();

  String _attemptKey = '';
  Timer? _feeTimer;
  Timer? _lookupTimer;
  int _feeTicket = 0;
  int _lookupTicket = 0;

  bool get isBank => channel.value == PaymentChannel.bank;

  List<Beneficiary> get filteredRecipients {
    final needle = query.value.trim().toLowerCase();
    if (needle.isEmpty) return recipients;
    return [
      for (final item in recipients)
        if (item.name.toLowerCase().contains(needle) ||
            item.identifier.contains(needle))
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

  double get amount => double.tryParse(amountText.value) ?? 0;

  Wallet? get sendWallet {
    for (final wallet in wallets) {
      if (wallet.currency == sendCurrency.value) return wallet;
    }
    return null;
  }

  Money get balance => sendWallet?.balance ?? Money.zero(sendCurrency.value);

  double get unitsPerPayout => payout.value.unitsOf(sendCurrency.value);

  double get receiveAmount => amount / unitsPerPayout;

  bool get isInsufficient => amount > 0 && amount + fee.value > balance.amount;

  bool get canContinueAmount =>
      amount > 0 && !isInsufficient && !isEstimating.value;

  void start(PaymentChannel next) {
    _cancelTimers();
    channel.value = next;
    recipients.clear();
    recipientsState.value = LoadState.idle;
    query.value = '';
    selected.value = null;
    payout.value = next == PaymentChannel.bank
        ? PayoutCurrency.ngn
        : PayoutCurrency.cny;
    _clearRecipientFields();
    sendCurrency.value = Currency.ngn;
    amountText.value = '';
    fee.value = 0;
    isEstimating.value = false;
    description.value = '';
    isSubmitting.value = false;
    record.value = null;
    failureMessage.value = null;
    _attemptKey = DateTime.now().microsecondsSinceEpoch.toString();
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
    selected.value = beneficiary;
    payout.value = PayoutCurrency.fromCountry(beneficiary.country);
  }

  void startNewRecipient() {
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
    amountText.value = value.replaceAll(',', '');
    _scheduleFee();
  }

  void chooseSendCurrency(Currency currency) {
    if (currency == sendCurrency.value) return;
    sendCurrency.value = currency;
    amountText.value = '';
    fee.value = 0;
    isEstimating.value = false;
    _feeTimer?.cancel();
  }

  void setDescription(String value) => description.value = value;

  Future<PaymentResult> submit(String pin) async {
    if (isSubmitting.value) return const PaymentResult.failed('');
    isSubmitting.value = true;
    try {
      final result = await _service.submit(
        attemptKey: _attemptKey,
        pin: pin,
        recipient: recipient,
        amount: amount,
        currency: sendCurrency.value,
        savesRecipient: savesRecipient.value,
        note: description.value,
      );
      record.value = result.record;
      failureMessage.value = result.message;
      if (result.isApproved) _refreshBalances();
      return result;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _refreshBalances() {
    loadWallets();
    if (Get.isRegistered<HomeController>()) Get.find<HomeController>().reload();
    if (Get.isRegistered<WalletController>()) {
      Get.find<WalletController>().load(isQuiet: true);
    }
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
    _feeTimer = Timer(_typingPause, _estimateFee);
  }

  Future<void> _estimateFee() async {
    final ticket = ++_feeTicket;
    try {
      final next = await _service.estimateFee(
        channel: channel.value,
        amount: amount,
        currency: sendCurrency.value,
      );
      if (ticket != _feeTicket) return;
      fee.value = next;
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
