import 'package:zolan/model/rates/rate_currency.dart';

class ExchangeRate {
  const ExchangeRate({
    required this.from,
    required this.to,
    required this.rate,
    required this.feePercent,
    required this.flatFee,
  });

  final RateCurrency from;
  final RateCurrency to;
  final double rate;
  final double feePercent;
  final double flatFee;

  double feeFor(double payAmount) => payAmount <= 0 ? 0 : flatFee + payAmount * feePercent / 100;
}
