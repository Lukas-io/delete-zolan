import 'package:zolan/model/common/currency.dart';

enum PayoutCurrency {
  ngn('NGN', 'Nigerian Naira', '₦', 'Nigeria', 0.00065),
  usd('USD', 'United States Dollar', r'$', 'United States', 1.0),
  cny('CNY', 'Chinese Yuan', '¥', 'China', 0.14),
  ghs('GHS', 'Ghanaian Cedis', 'GH₵', 'Ghana', 0.065),
  kes('KES', 'Kenyan Shilling', 'KSh', 'Kenya', 0.0077),
  zar('ZAR', 'South African Rand', 'R', 'South Africa', 0.055);

  const PayoutCurrency(
    this.code,
    this.name,
    this.symbol,
    this.country,
    this.usdPerUnit,
  );

  final String code;
  final String name;
  final String symbol;
  final String country;
  final double usdPerUnit;

  String get flagAsset => 'assets/flags/${code.toLowerCase()}.svg';

  Currency get walletEquivalent => Currency.fromCode(code);

  static PayoutCurrency fromCode(String? code) {
    return PayoutCurrency.values.firstWhere(
      (currency) => currency.code == code,
      orElse: () => PayoutCurrency.cny,
    );
  }

  static PayoutCurrency fromCountry(String? country) {
    return PayoutCurrency.values.firstWhere(
      (currency) => currency.country == country,
      orElse: () => PayoutCurrency.cny,
    );
  }

  double unitsOf(Currency from) => usdPerUnit / from.usdPerUnit;
}
