import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_rates.dart';
import 'package:zolan/model/wallet/rate.dart';

abstract interface class RatesRepository {
  Future<List<RateCurrency>> getCurrencies();

  Future<ExchangeRate> getRate({required RateCurrency from, required RateCurrency to});
}

class MockRatesRepository implements RatesRepository {
  @override
  Future<List<RateCurrency>> getCurrencies() async {
    await MockLatency.wait(MockCall.list);
    // TODO(api): M6 / draft 36, the API has no region field, regions are client side
    return MockRates.rateCurrencies;
  }

  @override
  Future<ExchangeRate> getRate({required RateCurrency from, required RateCurrency to}) async {
    await MockLatency.wait(MockCall.list);
    // TODO(api): M6 / draft 36, GET /transfer/rates, some rates are weeks old and carry no timestamp here
    return ExchangeRate(from: from, to: to, rate: MockRates.betweenCodes(from.code, to.code));
  }
}
