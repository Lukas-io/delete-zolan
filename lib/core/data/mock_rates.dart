import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/payment/payout_currency.dart';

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
  };

  static double between(Currency from, Currency to) => _usdPerUnit[from.code]! / _usdPerUnit[to.code]!;

  static double sendUnitsPerPayout(Currency send, PayoutCurrency payout) {
    return _usdPerUnit[payout.code]! / _usdPerUnit[send.code]!;
  }

  static double usdOf(Money value) => value.amount * _usdPerUnit[value.currency.code]!;

  static Money fromUsd(double usd, Currency currency) => Money(usd / _usdPerUnit[currency.code]!, currency);
}
