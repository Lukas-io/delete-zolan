import 'package:zolan/model/rates/rate_currency.dart';

class ExchangeRate {
  const ExchangeRate({required this.from, required this.to, required this.rate});

  final RateCurrency from;
  final RateCurrency to;
  final double rate;
}
