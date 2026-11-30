import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/core/copy/rates_copy.dart';
import 'package:zolan/core/data/rates_repository.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/rate.dart';

class RatesController extends GetxController with ZlLoads {
  RatesController(this._rates);

  static const String _defaultPayCode = 'NGN';
  static const String _fallbackPayCode = 'USD';
  static const String _comingSoonCode = 'KES';
  static const int _recentLimit = 3;

  final RatesRepository _rates;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<RateCurrency> currencies = <RateCurrency>[].obs;
  final Rxn<RateRegion> region = Rxn<RateRegion>();
  final RxString query = ''.obs;
  // TODO(suggest): persist recent currencies, they are mock and in memory only
  final RxList<String> recentCodes = <String>['CNY', 'USD', 'GHS'].obs;

  final Rxn<RateCurrency> pay = Rxn<RateCurrency>();
  final Rxn<RateCurrency> receive = Rxn<RateCurrency>();
  final Rxn<ExchangeRate> rate = Rxn<ExchangeRate>();
  final RxString payText = ''.obs;
  final RxString receiveText = ''.obs;
  final RxBool isJoining = false.obs;
  final RxBool hasJoined = false.obs;

  final ZlStaleGuard _guard = ZlStaleGuard();

  Map<RateRegion, List<RateCurrency>> sections({RateRegion? only, String search = ''}) {
    return {
      for (final value in RateRegion.values)
        if (only == null || only == value)
          value: [
            for (final currency in currencies)
              if (currency.region == value && currency.matches(search)) currency,
          ],
    }..removeWhere((_, list) => list.isEmpty);
  }

  List<RateCurrency> get recents => [
    for (final code in recentCodes)
      for (final currency in currencies)
        if (currency.code == code) currency,
  ];

  bool get isComingSoon => receive.value?.code == _comingSoonCode;

  double get payAmount => ZlAmountEntry.toDouble(payText.value);

  double get fee => 0;

  bool get canSend => rate.value != null && payAmount > 0 && !isComingSoon;

  Future<void> load({bool force = false}) async {
    if (state.value == LoadState.loading) return;
    if (!force && state.value == LoadState.loaded) return;
    final ticket = _guard.begin();
    final hasData = currencies.isNotEmpty;
    await trackLoad(
      state,
      _rates.getCurrencies,
      apply: currencies.assignAll,
      showsLoading: !hasData,
      keepsStateOnFailure: hasData,
      isStale: () => _guard.isStale(ticket),
    );
  }

  Future<void> reload() => load(force: true);

  void pickRegion(RateRegion? next) => region.value = next;

  void setQuery(String text) => query.value = text;

  Future<void> openCalculator(String code) async {
    await load();
    final target = _byCode(code);
    if (target == null) return;
    pay.value ??= _byCode(_defaultPayCode);
    payText.value = '';
    receiveText.value = '';
    hasJoined.value = false;
    await selectReceive(target);
  }

  Future<void> selectReceive(RateCurrency next) async {
    final current = pay.value;
    if (current == null) return;
    if (next.code == current.code) pay.value = receive.value ?? _byCode(_fallbackPayCode);
    receive.value = next;
    _remember(next.code);
    await _refreshRate();
  }

  void setPayText(String text) {
    payText.value = text;
    final current = rate.value;
    if (current == null) return;
    final amount = ZlAmountEntry.toDouble(text);
    receiveText.value = text.isEmpty ? '' : _plain(amount / current.rate, receive.value!.decimals);
  }

  void setReceiveText(String text) {
    receiveText.value = text;
    final current = rate.value;
    if (current == null) return;
    final amount = ZlAmountEntry.toDouble(text);
    payText.value = text.isEmpty ? '' : _plain(amount * current.rate, pay.value!.decimals);
  }

  Future<void> joinWaitlist() async {
    if (isJoining.value || hasJoined.value) return;
    isJoining.value = true;
    // TODO(api): draft 45, there is no waitlist endpoint, this only mock-succeeds
    await Future<void>.delayed(const Duration(milliseconds: 600));
    isJoining.value = false;
    hasJoined.value = true;
    ZlToast.success(RatesCopy.waitlistJoined);
  }

  Future<void> _refreshRate() async {
    final from = receive.value;
    final to = pay.value;
    if (from == null || to == null) return;
    rate.value = null;
    final fetched = await _rates.getRate(from: from, to: to);
    if (receive.value != from || pay.value != to) return;
    rate.value = fetched;
    setPayText(payText.value);
  }

  void _remember(String code) {
    recentCodes.remove(code);
    recentCodes.insert(0, code);
    if (recentCodes.length > _recentLimit) recentCodes.removeRange(_recentLimit, recentCodes.length);
  }

  RateCurrency? _byCode(String code) {
    final upper = code.toUpperCase();
    for (final currency in currencies) {
      if (currency.code == upper) return currency;
    }
    return null;
  }

  String _plain(double value, int decimals) {
    var text = value.toStringAsFixed(decimals);
    if (text.contains('.')) text = text.replaceFirst(RegExp(r'\.?0+$'), '');
    return text.replaceFirst('.', ZlAmountEntry.decimalSeparator);
  }

  @override
  void onClose() {
    _guard.cancel();
    super.onClose();
  }
}
