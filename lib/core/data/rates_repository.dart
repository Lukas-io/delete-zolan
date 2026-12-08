import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_rates.dart';
import 'package:zolan/model/rates/exchange_rate.dart';
import 'package:zolan/model/rates/rate_currency.dart';
import 'package:zolan/model/rates/rate_payout_option.dart';

abstract interface class RatesRepository {
  Future<List<RateCurrency>> getCurrencies();

  Future<ExchangeRate> getRate({required RateCurrency from, required RateCurrency to});

  Future<List<RatePayoutOption>> getPayoutOptions(RateCurrency currency);

  Future<bool> isOnWaitlist(RateCurrency currency);

  Future<void> joinWaitlist(RateCurrency currency);
}

class MockRatesRepository implements RatesRepository {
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
    return ExchangeRate(
      from: from,
      to: to,
      rate: MockRates.betweenCodes(from.code, to.code),
      feePercent: MockRates.feePercent,
      flatFee: MockRates.flatFeeOf(to.code),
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
