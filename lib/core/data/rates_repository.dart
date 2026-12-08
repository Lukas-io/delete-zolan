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
