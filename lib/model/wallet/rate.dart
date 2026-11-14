import 'package:zolan/model/common/currency.dart';

class ExchangeRate {
  const ExchangeRate({
    required this.from,
    required this.to,
    required this.rate,
    required this.change24h,
    required this.sparkline,
  });

  factory ExchangeRate.fromJson(Map<String, dynamic> json) {
    return ExchangeRate(
      from: Currency.fromCode(json['from'] as String),
      to: Currency.fromCode(json['to'] as String),
      rate: (json['rate'] as num).toDouble(),
      change24h: (json['change24h'] as num).toDouble(),
      sparkline: (json['sparkline'] as List<dynamic>)
          .map((value) => (value as num).toDouble())
          .toList(),
    );
  }

  final Currency from;
  final Currency to;
  final double rate;
  final double change24h;
  final List<double> sparkline;

  bool get isUp => change24h >= 0;

  double get inverse => rate == 0 ? 0 : 1 / rate;

  ExchangeRate copyWith({
    Currency? from,
    Currency? to,
    double? rate,
    double? change24h,
    List<double>? sparkline,
  }) {
    return ExchangeRate(
      from: from ?? this.from,
      to: to ?? this.to,
      rate: rate ?? this.rate,
      change24h: change24h ?? this.change24h,
      sparkline: sparkline ?? this.sparkline,
    );
  }

  Map<String, dynamic> toJson() => {
    'from': from.code,
    'to': to.code,
    'rate': rate,
    'change24h': change24h,
    'sparkline': sparkline,
  };
}
