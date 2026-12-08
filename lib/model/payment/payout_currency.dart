import 'package:zolan/model/common/currency.dart';

enum PayoutCurrency {
  ngn('NGN', 'Nigerian Naira', '₦', 'Nigeria'),
  usd('USD', 'United States Dollar', r'$', 'United States of America'),
  eur('EUR', 'Euro', '€', 'Europe'),
  gbp('GBP', 'British Pound', '£', 'United Kingdom'),
  cny('CNY', 'Chinese Yuan', '¥', 'China'),
  inr('INR', 'Indian Rupee', '₹', 'India'),
  hkd('HKD', 'Hong Kong Dollar', r'HK$', 'Hong Kong'),
  ghs('GHS', 'Ghanaian Cedis', 'GH₵', 'Ghana'),
  kes('KES', 'Kenyan Shilling', 'KSh', 'Kenya'),
  zar('ZAR', 'South African Rand', 'R', 'South Africa'),
  usdc('USDC', 'USDC', r'$', 'Stablecoin'),
  usdt('USDT', 'Tether', r'$', 'Stablecoin');

  const PayoutCurrency(this.code, this.name, this.symbol, this.country);

  final String code;
  final String name;
  final String symbol;
  final String country;

  // TODO(design) N35: no flag drawn for India and Hong Kong, the globe stands in
  String get flagAsset {
    return switch (this) {
      PayoutCurrency.inr || PayoutCurrency.hkd => 'assets/flags/globe.svg',
      _ => 'assets/flags/${code.toLowerCase()}.svg',
    };
  }

  bool get isStablecoin => this == PayoutCurrency.usdc || this == PayoutCurrency.usdt;

  Currency get walletEquivalent => Currency.fromCode(code);

  static PayoutCurrency fromCode(String? code) {
    return PayoutCurrency.values.firstWhere((currency) => currency.code == code, orElse: () => PayoutCurrency.cny);
  }

  static PayoutCurrency fromCountry(String? country) {
    return PayoutCurrency.values.firstWhere(
      (currency) => currency.country == country,
      orElse: () => PayoutCurrency.cny,
    );
  }
}
