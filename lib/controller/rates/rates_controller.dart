import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/core/services/zl_stale_guard.dart';
import 'package:zolan/core/data/rates_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/rates/exchange_rate.dart';
import 'package:zolan/model/rates/rate_currency.dart';
import 'package:zolan/model/rates/rate_defaults.dart';
import 'package:zolan/model/rates/rate_quote.dart';
import 'package:zolan/model/rates/rate_payout_option.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';

typedef _RatesCatalog = ({List<RateCurrency> currencies, RateDefaults defaults});

class RatesController extends GetxController with ZlLoads {
  RatesController(this._rates);

  static const Duration _quoteDelay = Duration(milliseconds: 250);

  final RatesRepository _rates;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<RateCurrency> currencies = <RateCurrency>[].obs;
  final Rxn<RateRegion> region = Rxn<RateRegion>();
  // TODO(suggest): persist recent currencies, they are mock and in memory only
  final RxList<String> recentCodes = <String>[].obs;

  final Rxn<RateCurrency> pay = Rxn<RateCurrency>();
  final Rxn<RateCurrency> receive = Rxn<RateCurrency>();
  final Rxn<ExchangeRate> rate = Rxn<ExchangeRate>();
  final Rxn<RateQuote> quote = Rxn<RateQuote>();
  final Rxn<RateDefaults> defaults = Rxn<RateDefaults>();
  final RxList<RatePayoutOption> payoutOptions = <RatePayoutOption>[].obs;
  final Rxn<RatePayoutOption> payout = Rxn<RatePayoutOption>();
  final RxString payText = ''.obs;
  final RxString receiveText = ''.obs;
  final RxBool isJoining = false.obs;
  final RxBool hasJoined = false.obs;

  final ZlStaleGuard _guard = ZlStaleGuard();
  final ZlStaleGuard _quotes = ZlStaleGuard();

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

  bool get isComingSoon => !(receive.value?.isLive ?? true);

  double get payAmount => ZlAmountEntry.toDouble(payText.value);

  double get fee => quote.value?.fee ?? 0;

  double get amountWeSend => quote.value?.net ?? 0;

  bool get canSend => rate.value != null && payAmount > 0 && payout.value != null && !isComingSoon;

  Future<void> load({bool force = false}) async {
    if (state.value == LoadState.loading) return;
    if (!force && state.value == LoadState.loaded) return;
    final ticket = _guard.begin();
    final hasData = currencies.isNotEmpty;
    await trackLoad(
      state,
      _fetchCatalog,
      apply: _applyCatalog,
      showsLoading: !hasData,
      keepsStateOnFailure: hasData,
      isStale: () => _guard.isStale(ticket),
    );
  }

  Future<_RatesCatalog> _fetchCatalog() async {
    final fetchedCurrencies = _rates.getCurrencies();
    final fetchedDefaults = _rates.getDefaults();
    return (currencies: await fetchedCurrencies, defaults: await fetchedDefaults);
  }

  void _applyCatalog(_RatesCatalog catalog) {
    currencies.assignAll(catalog.currencies);
    defaults.value = catalog.defaults;
    if (recentCodes.isEmpty) recentCodes.assignAll(catalog.defaults.recentCodes);
  }

  Future<void> reload() => load(force: true);

  void pickRegion(RateRegion? next) => region.value = next;

  Future<void> openCalculator(String code) async {
    await load();
    final target = _byCode(code);
    if (target == null) return;
    pay.value ??= _byCode(defaults.value?.payCode ?? '');
    payText.value = '';
    receiveText.value = '';
    await selectReceive(target);
  }

  Future<void> selectReceive(RateCurrency next) async {
    final current = pay.value;
    if (current == null) return;
    if (next.code == current.code) pay.value = receive.value ?? _byCode(defaults.value?.fallbackPayCode ?? '');
    receive.value = next;
    _remember(next.code);
    await Future.wait([_refreshRate(), _refreshPayoutOptions(next), _refreshWaitlist(next)]);
  }

  void selectPayout(RatePayoutOption option) => payout.value = option;

  void setPayText(String text) {
    payText.value = text;
    _requote(RateSide.pay, text);
  }

  void setReceiveText(String text) {
    receiveText.value = text;
    _requote(RateSide.receive, text);
  }

  Future<void> joinWaitlist() async {
    final target = receive.value;
    if (target == null || isJoining.value || hasJoined.value) return;
    isJoining.value = true;
    try {
      await _rates.joinWaitlist(target);
      hasJoined.value = true;
      ZlHaptics.success();
      ZlToast.success(ZlL10n.strings.ratesWaitlistJoined);
    } on ZlApiException catch (error) {
      ZlHaptics.error();
      ZlToast.error(error.message);
    } finally {
      isJoining.value = false;
    }
  }

  Future<void> _refreshRate() async {
    final from = receive.value;
    final to = pay.value;
    if (from == null || to == null) return;
    rate.value = null;
    try {
      final fetched = await _rates.getRate(from: from, to: to);
      if (receive.value != from || pay.value != to) return;
      rate.value = fetched;
      setPayText(payText.value);
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
    }
  }

  Future<void> _refreshPayoutOptions(RateCurrency target) async {
    payout.value = null;
    payoutOptions.clear();
    try {
      final options = await _rates.getPayoutOptions(target);
      if (receive.value != target) return;
      payoutOptions.assignAll(options);
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
    }
  }

  Future<void> _refreshWaitlist(RateCurrency target) async {
    hasJoined.value = false;
    if (target.isLive) return;
    try {
      final joined = await _rates.isOnWaitlist(target);
      if (receive.value == target) hasJoined.value = joined;
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
    }
  }

  void _requote(RateSide side, String text) {
    _quotes.cancel();
    final from = receive.value;
    final to = pay.value;
    final amount = ZlAmountEntry.toDouble(text);
    if (from == null || to == null || text.isEmpty || amount <= 0) {
      quote.value = null;
      if (text.isEmpty) _clearOpposite(side);
      return;
    }
    final ticket = _quotes.begin();
    _quotes.debounce(_quoteDelay, () => _fetchQuote(ticket, from, to, side, amount));
  }

  Future<void> _fetchQuote(int ticket, RateCurrency from, RateCurrency to, RateSide side, double amount) async {
    try {
      final fetched = await _rates.quote(from: from, to: to, amount: amount, side: side);
      if (_quotes.isStale(ticket)) return;
      quote.value = fetched;
      if (side == RateSide.pay) {
        receiveText.value = _plain(fetched.receiveAmount, from.decimals);
      } else {
        payText.value = _plain(fetched.payAmount, to.decimals);
      }
    } on ZlApiException catch (error) {
      if (!_quotes.isStale(ticket)) ZlToast.error(error.message);
    }
  }

  void _clearOpposite(RateSide side) {
    if (side == RateSide.pay) {
      receiveText.value = '';
    } else {
      payText.value = '';
    }
  }

  void _remember(String code) {
    final limit = defaults.value?.recentLimit ?? recentCodes.length;
    recentCodes.remove(code);
    recentCodes.insert(0, code);
    if (recentCodes.length > limit) recentCodes.removeRange(limit, recentCodes.length);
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
    _quotes.cancel();
    super.onClose();
  }
}
