import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_rates.dart';
import 'package:zolan/model/rates/exchange_rate.dart';
import 'package:zolan/model/rates/rate_currency.dart';
import 'package:zolan/model/rates/rate_defaults.dart';
import 'package:zolan/model/rates/rate_quote.dart';
import 'package:zolan/model/rates/rate_payout_option.dart';

abstract interface class RatesRepository {
  Future<RateDefaults> getDefaults();

  Future<List<RateCurrency>> getCurrencies();

  Future<ExchangeRate> getRate({required RateCurrency from, required RateCurrency to});

  Future<RateQuote> quote({
    required RateCurrency from,
    required RateCurrency to,
    required double amount,
    required RateSide side,
  });

  Future<List<RatePayoutOption>> getPayoutOptions(RateCurrency currency);

  Future<bool> isOnWaitlist(RateCurrency currency);

  Future<void> joinWaitlist(RateCurrency currency);
}

class MockRatesRepository implements RatesRepository {
  @override
  // TODO(api): GAPS S69
  Future<RateDefaults> getDefaults() async {
    await MockLatency.wait();
    return const RateDefaults(
      payCode: MockRates.defaultPayCode,
      fallbackPayCode: MockRates.fallbackPayCode,
      recentLimit: MockRates.recentLimit,
      recentCodes: MockRates.recentCodes,
    );
  }

  @override
  Future<List<RateCurrency>> getCurrencies() async {
    await MockLatency.wait(MockCall.list);
    // TODO(api): GAPS S60, M6 / draft 36, the API has no region or live flag, both are client side
    return MockRates.rateCurrencies;
  }

  @override
  Future<ExchangeRate> getRate({required RateCurrency from, required RateCurrency to}) async {
    await MockLatency.wait(MockCall.list);
    // TODO(api): GAPS S60, M6 / draft 36, GET /transfer/rates, some rates are weeks old and carry no timestamp or fees here
    return ExchangeRate(from: from, to: to, rate: MockRates.betweenCodes(from.code, to.code));
  }

  @override
  // TODO(api): GAPS S69
  Future<RateQuote> quote({
    required RateCurrency from,
    required RateCurrency to,
    required double amount,
    required RateSide side,
  }) async {
    await MockLatency.wait(MockCall.lookup);
    final rate = MockRates.betweenCodes(from.code, to.code);
    final payAmount = side == RateSide.pay ? amount : amount * rate;
    final receiveAmount = side == RateSide.pay ? amount / rate : amount;
    final fee = payAmount <= 0 ? 0.0 : MockRates.flatFeeOf(to.code) + payAmount * MockRates.feePercent / 100;
    return RateQuote(
      payAmount: payAmount,
      receiveAmount: receiveAmount,
      fee: fee,
      net: (payAmount - fee).clamp(0, double.infinity),
    );
  }

  @override
  Future<List<RatePayoutOption>> getPayoutOptions(RateCurrency currency) async {
    await MockLatency.wait();
    return MockRates.payoutOptionsOf(currency.code);
  }

  @override
  Future<bool> isOnWaitlist(RateCurrency currency) async {
    await MockLatency.wait();
    return MockRates.waitlistCodes.contains(currency.code);
  }

  @override
  Future<void> joinWaitlist(RateCurrency currency) async {
    await MockLatency.wait(MockCall.action);
    // TODO(api): GAPS S62, there is no waitlist endpoint
    MockRates.waitlistCodes.add(currency.code);
  }
}
