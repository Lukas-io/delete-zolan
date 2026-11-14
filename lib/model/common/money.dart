import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/common/currency.dart';

class Money {
  const Money(this.amount, this.currency);

  const Money.zero(this.currency) : amount = 0;

  factory Money.fromJson(Map<String, dynamic> json) {
    return Money(
      (json['amount'] as num).toDouble(),
      Currency.fromCode(json['currency'] as String),
    );
  }

  final double amount;
  final Currency currency;

  bool get isZero => amount == 0;

  bool get isNegative => amount < 0;

  bool get isPositive => amount > 0;

  String get formatted => ZlFormat.money(this);

  Money abs() => Money(amount.abs(), currency);

  Money operator -() => Money(-amount, currency);

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money(amount + other.amount, currency);
  }

  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money(amount - other.amount, currency);
  }

  Money operator *(num factor) => Money(amount * factor, currency);

  bool operator <(Money other) {
    _assertSameCurrency(other);
    return amount < other.amount;
  }

  bool operator <=(Money other) {
    _assertSameCurrency(other);
    return amount <= other.amount;
  }

  bool operator >(Money other) {
    _assertSameCurrency(other);
    return amount > other.amount;
  }

  bool operator >=(Money other) {
    _assertSameCurrency(other);
    return amount >= other.amount;
  }

  Money copyWith({double? amount, Currency? currency}) {
    return Money(amount ?? this.amount, currency ?? this.currency);
  }

  Money convertTo(Currency target) {
    if (target == currency) return this;
    final usd = amount * currency.usdPerUnit;
    return Money(usd / target.usdPerUnit, target);
  }

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'currency': currency.code,
  };

  void _assertSameCurrency(Money other) {
    if (other.currency != currency) {
      throw ArgumentError(
        'Currency mismatch: ${currency.code} and ${other.currency.code}',
      );
    }
  }

  @override
  bool operator ==(Object other) {
    return other is Money &&
        other.amount == amount &&
        other.currency == currency;
  }

  @override
  int get hashCode => Object.hash(amount, currency);

  @override
  String toString() => formatted;
}
