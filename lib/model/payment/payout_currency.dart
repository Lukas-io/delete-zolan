import 'package:zolan/model/common/currency.dart';

enum PayoutCurrency {
  ngn('NGN', 'Nigerian Naira', '₦', 'Nigeria'),
  usd('USD', 'United States Dollar', r'$', 'United States'),
  cny('CNY', 'Chinese Yuan', '¥', 'China'),
  ghs('GHS', 'Ghanaian Cedis', 'GH₵', 'Ghana'),
  kes('KES', 'Kenyan Shilling', 'KSh', 'Kenya'),
  zar('ZAR', 'South African Rand', 'R', 'South Africa');

  const PayoutCurrency(this.code, this.name, this.symbol, this.country);

  final String code;
  final String name;
  final String symbol;
  final String country;

  String get flagAsset => 'assets/flags/${code.toLowerCase()}.svg';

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
