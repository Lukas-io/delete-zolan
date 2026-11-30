import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/payment/payout_currency.dart';
import 'package:zolan/model/wallet/rate.dart';

abstract final class MockRates {
  // TODO(api): fixed rate table, the server sends rates with every quote and preview
  static const Map<String, double> _usdPerUnit = {
    'NGN': 0.00065,
    'USD': 1.0,
    'GBP': 1.27,
    'EUR': 1.08,
    'USDT': 1.0,
    'USDC': 1.0,
    'CNY': 0.14,
    'GHS': 0.065,
    'KES': 0.0077,
    'ZAR': 0.055,
    'INR': 0.012,
    'HKD': 0.128,
  };

  static const List<RateCurrency> rateCurrencies = [
    RateCurrency(
      code: 'USD',
      symbol: r'$',
      country: 'United States',
      name: 'United States Dollar',
      region: RateRegion.global,
    ),
    RateCurrency(
      code: 'GBP',
      symbol: '£',
      country: 'United Kingdom',
      name: 'British Pounds',
      region: RateRegion.global,
    ),
    RateCurrency(code: 'EUR', symbol: '€', country: 'Eurozone', name: 'Euro', region: RateRegion.global),
    RateCurrency(code: 'NGN', symbol: '₦', country: 'Nigeria', name: 'Nigerian Naira', region: RateRegion.africa),
    RateCurrency(code: 'KES', symbol: 'KSh', country: 'Kenya', name: 'Kenyan Shilling', region: RateRegion.africa),
    RateCurrency(code: 'GHS', symbol: 'GH₵', country: 'Ghana', name: 'Ghanaian Cedis', region: RateRegion.africa),
    RateCurrency(
      code: 'ZAR',
      symbol: 'R',
      country: 'South Africa',
      name: 'South African Rand',
      region: RateRegion.africa,
    ),
    RateCurrency(code: 'CNY', symbol: '¥', country: 'China', name: 'Chinese Yuan', region: RateRegion.asia),
  ];

  static double between(Currency from, Currency to) => betweenCodes(from.code, to.code);

  static double betweenCodes(String from, String to) => _usdPerUnit[from]! / _usdPerUnit[to]!;

  static double sendUnitsPerPayout(Currency send, PayoutCurrency payout) {
    return _usdPerUnit[payout.code]! / _usdPerUnit[send.code]!;
  }

  static double usdOf(Money value) => value.amount * _usdPerUnit[value.currency.code]!;

  static Money fromUsd(double usd, Currency currency) => Money(usd / _usdPerUnit[currency.code]!, currency);
}
