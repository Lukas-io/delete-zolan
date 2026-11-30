import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/payment/payment_service.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_directory.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/payment/payout_currency.dart';

class RecipientFormController extends GetxController {
  RecipientFormController(this._service, this.channel)
    : payout = (channel == PaymentChannel.bank ? PayoutCurrency.ngn : PayoutCurrency.cny).obs;

  static const Duration _typingPause = Duration(milliseconds: 350);
  static const int lookupDigits = 10;

  final PaymentService _service;
  final PaymentChannel channel;
  final ZlStaleGuard _lookups = ZlStaleGuard();

  final Rx<PayoutCurrency> payout;
  final Rxn<String> bank = Rxn<String>();
  final Rxn<String> accountType = Rxn<String>();
  final RxString accountNumber = ''.obs;
  final RxString accountName = ''.obs;
  final RxString accountId = ''.obs;
  final RxBool savesRecipient = true.obs;
  final RxBool isResolvingName = false.obs;
  final RxnString lookupError = RxnString();
  final RxBool isReadingQr = false.obs;

  bool get isBank => channel == PaymentChannel.bank;

  List<String> get banks => PaymentDirectory.banksIn(payout.value);

  PaymentRecipient get recipient {
    return PaymentRecipient(
      channel: channel,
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
    return bank.value != null && accountType.value != null && accountNumber.value.trim().length >= lookupDigits;
  }

  void clear() {
    _cancelLookup();
    bank.value = null;
    accountType.value = null;
    accountNumber.value = '';
    accountName.value = '';
    accountId.value = '';
    savesRecipient.value = true;
    isReadingQr.value = false;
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

  // TODO(off-design): hidden until the new design includes it
  // Future<void> readQrCode() async {
  //   if (isReadingQr.value) return;
  //   isReadingQr.value = true;
  //   try {
  //     final code = await _service.readQrCode();
  //     accountId.value = code.id;
  //     accountName.value = code.name;
  //   } finally {
  //     isReadingQr.value = false;
  //   }
  // }

  void _scheduleLookup() {
    _lookups.cancel();
    final isReady = isBank && bank.value != null && accountNumber.value.trim().length >= lookupDigits;
    isResolvingName.value = isReady;
    if (isReady) _lookups.debounce(_typingPause, _lookupName);
  }

  Future<void> _lookupName() async {
    final ticket = _lookups.begin();
    try {
      final name = await _service.lookupAccountName(
        payout: payout.value,
        accountNumber: accountNumber.value.trim(),
        bankName: bank.value,
      );
      if (_lookups.isStale(ticket)) return;
      accountName.value = name;
      lookupError.value = null;
    } on Object catch (error) {
      if (_lookups.isStale(ticket)) return;
      lookupError.value = error is ZlApiException ? error.message : error.toString();
    }
    isResolvingName.value = false;
  }

  void _cancelLookup() {
    _lookups.cancel();
    isResolvingName.value = false;
  }

  @override
  void onClose() {
    _lookups.cancel();
    super.onClose();
  }
}
