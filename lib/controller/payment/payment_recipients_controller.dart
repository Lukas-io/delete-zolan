import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/core/services/payment/payment_service.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/payment_channel.dart';

class PaymentRecipientsController extends GetxController with ZlLoads {
  PaymentRecipientsController(this._service);

  final PaymentService _service;

  final Rx<LoadState> recipientsState = LoadState.idle.obs;
  final RxList<Beneficiary> recipients = <Beneficiary>[].obs;
  final RxString query = ''.obs;
  final Rxn<Currency> recipientCurrency = Rxn<Currency>();
  final Rxn<Beneficiary> selected = Rxn<Beneficiary>();
  final RxSet<String> removing = <String>{}.obs;

  bool get hasRecipientCurrencyFilter => recipientCurrencies.length > 1;

  List<Currency> get recipientCurrencies {
    final present = {for (final item in recipients) item.currency};
    return [
      for (final currency in CurrencyDirectory.all)
        if (present.contains(currency)) currency,
    ];
  }

  Currency? get activeRecipientCurrency {
    final picked = recipientCurrency.value;
    return hasRecipientCurrencyFilter && recipientCurrencies.contains(picked) ? picked : null;
  }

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

  @override
  void onReady() {
    super.onReady();
    _service.catalog().ignore();
    load();
  }

  Future<void> load({bool isQuiet = false}) {
    return trackLoad(recipientsState, _service.recipients, apply: recipients.assignAll, showsLoading: !isQuiet);
  }

  Future<List<PaymentChannel>> paymentTypes() async => (await _service.catalog()).channels;

  void pickRecipientCurrency(Currency? next) => recipientCurrency.value = next;

  void select(Beneficiary? beneficiary) => selected.value = beneficiary;

  void beginRemoval(Beneficiary beneficiary) => removing.add(beneficiary.id);

  Future<void> remove(Beneficiary beneficiary) async {
    recipients.removeWhere((item) => item.id == beneficiary.id);
    removing.remove(beneficiary.id);
    try {
      await _service.removeRecipient(beneficiary.id);
    } on Object catch (error) {
      loadError.value = error.toString();
      await load();
    }
  }
}
