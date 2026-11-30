import 'package:get/get.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/rate.dart';

class RatesController extends GetxController {
  RatesController(this._wallets);

  static const double defaultAmount = 100;

  final WalletRepository _wallets;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<ExchangeRate> rates = <ExchangeRate>[].obs;
  final Rx<Currency> from = Currency.usd.obs;
  final Rx<Currency> to = Currency.ngn.obs;
  final Rxn<Currency> filter = Rxn<Currency>();
  final RxDouble amount = defaultAmount.obs;

  int _generation = 0;
  bool _isClosed = false;

  List<ExchangeRate> get visibleRates {
    final target = filter.value;
    return target == null ? rates.toList() : rates.where((rate) => rate.to == target).toList();
  }

  List<Currency> get filterOptions => [
    for (final currency in Currency.values)
      if (currency != from.value) currency,
  ];

  double get converted {
    for (final rate in rates) {
      if (rate.to == to.value) return amount.value * rate.rate;
    }
    // TODO(api): hard-coded rates, use the server quote
    return amount.value * from.value.usdPerUnit / to.value.usdPerUnit;
  }

  Future<void> load({bool force = false}) async {
    if (state.value == LoadState.loading) return;
    if (!force && state.value == LoadState.loaded) return;
    final base = from.value;
    final generation = ++_generation;
    if (rates.isEmpty) state.value = LoadState.loading;
    try {
      final found = await _wallets.getRates(base: base);
      if (_isClosed || generation != _generation) return;
      rates.assignAll(found);
      state.value = LoadState.loaded;
    } catch (_) {
      if (_isClosed || generation != _generation) return;
      if (rates.isEmpty) state.value = LoadState.failed;
    }
  }

  Future<void> reload() => load(force: true);

  void setAmount(String text) {
    amount.value = ZlAmountEntry.toDouble(text);
  }

  Future<void> setFrom(Currency next) async {
    if (next == from.value) return;
    if (next == to.value) to.value = from.value;
    from.value = next;
    if (filter.value == next) filter.value = null;
    await _reloadBase();
  }

  void setTo(Currency next) {
    if (next == to.value) return;
    if (next == from.value) {
      setFrom(to.value);
      return;
    }
    to.value = next;
  }

  void pickFilter(Currency? next) => filter.value = next;

  Future<void> _reloadBase() async {
    _generation++;
    rates.clear();
    state.value = LoadState.idle;
    await load(force: true);
  }

  @override
  void onClose() {
    _isClosed = true;
    super.onClose();
  }
}
