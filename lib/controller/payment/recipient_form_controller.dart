import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/core/copy/security_copy.dart';
import 'package:zolan/core/services/payment/payment_service.dart';
import 'package:zolan/core/services/zl_account_name_lookup.dart';
import 'package:zolan/core/validation/zl_validation.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/corridor.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/payment/payment_catalog.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/payment/payout_currency.dart';

class RecipientFormController extends GetxController with ZlLoads {
  RecipientFormController(this._service, this.channel, {String? payoutCode}) : _requestedPayoutCode = payoutCode;

  final PaymentService _service;
  final PaymentChannel channel;
  final String? _requestedPayoutCode;
  final ZlAccountNameLookup _lookup = ZlAccountNameLookup();
  final Map<RecipientField, RxString> _texts = {};

  final Rx<LoadState> catalogState = LoadState.idle.obs;
  final Rxn<PaymentCatalog> catalog = Rxn<PaymentCatalog>();
  final Rxn<PayoutCurrency> payout = Rxn<PayoutCurrency>();
  final Rxn<String> bank = Rxn<String>();
  final Rxn<String> accountType = Rxn<String>();
  // TODO(api): every recipient field beyond China (bank name, account type, routing, IBAN, IFSC, bank code, network, address) has no known server field (M3, draft 12)
  final RxMap<RecipientField, String> extras = <RecipientField, String>{}.obs;
  final RxString accountNumber = ''.obs;
  final RxString accountName = ''.obs;
  final RxString accountId = ''.obs;
  final RxBool savesRecipient = true.obs;
  final RxBool isReadingQr = false.obs;

  bool get isBank => channel == PaymentChannel.bank;

  PayoutCurrency get selectedPayout => payout.value!;

  RxBool get isResolvingName => _lookup.isResolving;

  RxnString get lookupError => _lookup.error;

  Corridor get corridor {
    final loaded = catalog.value;
    if (loaded == null) {
      return Corridor(kind: CorridorKind.bank, channel: channel, currency: payout.value, fields: const []);
    }
    return loaded.corridorOf(channel, selectedPayout, recipientType: extras[RecipientField.recipientType]);
  }

  List<String> optionsOf(RecipientField field) => catalog.value?.optionsOf(field, corridor) ?? const [];

  @override
  void onReady() {
    super.onReady();
    loadCatalog();
  }

  Future<void> loadCatalog() => trackLoad(catalogState, _service.catalog, apply: _applyCatalog);

  void _applyCatalog(PaymentCatalog value) {
    catalog.value = value;
    payout.value ??= value.payoutOfCode(_requestedPayoutCode) ?? value.defaultPayoutOf(channel);
  }

  String? valueOf(RecipientField field) {
    return switch (field) {
      RecipientField.bankName => bank.value,
      RecipientField.accountType => accountType.value,
      RecipientField.accountNumber => accountNumber.value,
      RecipientField.accountName => accountName.value,
      RecipientField.walletId => accountId.value,
      RecipientField.currency => selectedPayout.code,
      RecipientField.country => corridor.kind == CorridorKind.euro ? extras[field] : selectedPayout.country,
      _ => extras[field],
    };
  }

  void setValue(RecipientField field, String value) {
    switch (field) {
      case RecipientField.bankName:
        chooseBank(value);
      case RecipientField.accountType:
        chooseAccountType(value);
      case RecipientField.accountNumber:
        setAccountNumber(value);
      case RecipientField.accountName:
        setAccountName(value);
      case RecipientField.walletId:
        setAccountId(value);
      case RecipientField.currency:
        final next = catalog.value?.payoutOfCode(value);
        if (next != null) choosePayout(next);
      default:
        extras[field] = value;
        _texts[field]?.value = value;
    }
  }

  RxString textOf(RecipientField field) {
    return switch (field) {
      RecipientField.accountNumber => accountNumber,
      RecipientField.accountName => accountName,
      RecipientField.walletId => accountId,
      _ => _texts.putIfAbsent(field, () => RxString(extras[field] ?? '')),
    };
  }

  PaymentRecipient get recipient {
    return PaymentRecipient(
      channel: channel,
      name: _fullName,
      identifier: _identifier,
      payout: selectedPayout,
      bankName: bank.value ?? extras[RecipientField.network],
      accountType: accountType.value,
    );
  }

  ZlValidation validateAddress(String value) {
    final network = catalog.value?.cryptoNetworkOfLabel(valueOf(RecipientField.network));
    if (network == null) return const ZlValidation.invalid(SecurityCopy.addressNetworkUnknown);
    return network.addressRule.validate(value);
  }

  String _filled(RecipientField field) => (valueOf(field) ?? '').trim();

  String get _fullName {
    final recipientName = _filled(RecipientField.recipientName);
    if (recipientName.isNotEmpty) return recipientName;
    final accountName = _filled(RecipientField.accountName);
    if (accountName.isNotEmpty) return accountName;
    return '${_filled(RecipientField.firstName)} ${_filled(RecipientField.lastName)}'.trim();
  }

  String get _identifier {
    return switch (corridor.kind) {
      CorridorKind.wallet => _filled(RecipientField.walletId),
      CorridorKind.stablecoin => _filled(RecipientField.walletAddress),
      CorridorKind.mobileMoney => _filled(RecipientField.phone),
      CorridorKind.euro => _filled(RecipientField.iban),
      _ => _filled(RecipientField.accountNumber),
    };
  }

  // TODO(design) N44: field validation errors are not drawn for any corridor, only the non-empty rule applies beyond NUBAN
  bool get canContinueDetails {
    final fields = corridor.fields;
    if (fields.any((field) => _filled(field).isEmpty)) return false;
    return !corridor.looksUpName || _hasLookupDigits;
  }

  bool get _hasLookupDigits => corridor.accountNumberRule?.hasMinimum(accountNumber.value.trim()) ?? true;

  void clear() {
    _lookup.cancel();
    bank.value = null;
    accountType.value = null;
    accountNumber.value = '';
    accountName.value = '';
    accountId.value = '';
    extras.clear();
    for (final text in _texts.values) {
      text.value = '';
    }
    savesRecipient.value = true;
    isReadingQr.value = false;
  }

  void choosePayout(PayoutCurrency next) {
    if (next == payout.value) return;
    payout.value = next;
    bank.value = null;
    accountType.value = null;
    extras.clear();
    for (final text in _texts.values) {
      text.value = '';
    }
    _lookup.cancel();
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
      final code = await _service.readQrCode(channel);
      accountId.value = code.id;
      accountName.value = code.name;
    } finally {
      isReadingQr.value = false;
    }
  }

  void _scheduleLookup() {
    final isReady =
        corridor.looksUpName && bank.value != null && _hasLookupDigits && accountNumber.value.trim().isNotEmpty;
    _lookup.schedule(
      isReady: isReady,
      resolve: () => _service.lookupAccountName(
        payout: selectedPayout,
        accountNumber: accountNumber.value.trim(),
        bankName: bank.value,
      ),
      onResolved: (name) => accountName.value = name,
    );
  }

  @override
  void onClose() {
    _lookup.dispose();
    super.onClose();
  }
}
