import 'package:zolan/model/common/money.dart';

class ConversionQuote {
  const ConversionQuote({
    required this.id,
    required this.from,
    required this.to,
    required this.rate,
    required this.fee,
    required this.expiresAt,
  });

  factory ConversionQuote.fromJson(Map<String, dynamic> json) {
    return ConversionQuote(
      id: json['id'] as String,
      from: Money.fromJson(json['from'] as Map<String, dynamic>),
      to: Money.fromJson(json['to'] as Map<String, dynamic>),
      rate: (json['rate'] as num).toDouble(),
      fee: Money.fromJson(json['fee'] as Map<String, dynamic>),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
    );
  }

  final String id;
  final Money from;
  final Money to;
  final double rate;
  final Money fee;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  Duration get remaining {
    final left = expiresAt.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  ConversionQuote copyWith({
    String? id,
    Money? from,
    Money? to,
    double? rate,
    Money? fee,
    DateTime? expiresAt,
  }) {
    return ConversionQuote(
      id: id ?? this.id,
      from: from ?? this.from,
      to: to ?? this.to,
      rate: rate ?? this.rate,
      fee: fee ?? this.fee,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'from': from.toJson(),
    'to': to.toJson(),
    'rate': rate,
    'fee': fee.toJson(),
    'expiresAt': expiresAt.toIso8601String(),
  };
}
