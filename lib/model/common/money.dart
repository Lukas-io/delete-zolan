import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/model/common/currency.dart';

class Money {
  Money(double amount, this.currency) : minor = _toMinor(amount, currency);

  const Money.fromMinor(this.minor, this.currency);

  const Money.zero(this.currency) : minor = 0;

  factory Money.parse(String text, Currency currency) {
    final parsed = tryParse(text, currency);
    if (parsed == null) throw FormatException('Not a valid amount', text);
    return parsed;
  }

  factory Money.fromJson(Map<String, dynamic> json) {
    final currency = Currency.fromCode(json['currency'] as String);
    final minor = json['minor'];
    if (minor is int) return Money.fromMinor(minor, currency);
    return Money((json['amount'] as num).toDouble(), currency);
  }

  static Money? tryParse(String text, Currency currency) {
    final cleaned = ZlAmountEntry.canonical(text);
    final match = RegExp(r'^(-)?(\d*)(?:\.(\d*))?$').firstMatch(cleaned);
    if (match == null) return null;
    final whole = match.group(2) ?? '';
    final fraction = match.group(3) ?? '';
    if (whole.isEmpty && fraction.isEmpty) return null;
    if (fraction.length > currency.decimals) return null;
    final digits = '${whole.isEmpty ? '0' : whole}${fraction.padRight(currency.decimals, '0')}';
    final value = int.tryParse(digits);
    if (value == null) return null;
    return Money.fromMinor(match.group(1) == null ? value : -value, currency);
  }

  final int minor;
  final Currency currency;

  double get amount => minor / _factorOf(currency);

  String get decimalString {
    final factor = _factorOf(currency);
    final absolute = minor.abs();
    final fraction = (absolute % factor).toString().padLeft(currency.decimals, '0');
    final sign = minor < 0 ? '-' : '';
    return '$sign${absolute ~/ factor}.$fraction';
  }

  bool get isZero => minor == 0;

  bool get isNegative => minor < 0;

  bool get isPositive => minor > 0;

  String get formatted => ZlFormat.money(this);

  Money abs() => Money.fromMinor(minor.abs(), currency);

  Money operator -() => Money.fromMinor(-minor, currency);

  Money operator +(Money other) {
    _assertSameCurrency(other);
    return Money.fromMinor(minor + other.minor, currency);
  }

  Money operator -(Money other) {
    _assertSameCurrency(other);
    return Money.fromMinor(minor - other.minor, currency);
  }

  Money operator *(num factor) => Money.fromMinor((minor * factor).round(), currency);

  bool operator <(Money other) {
    _assertSameCurrency(other);
    return minor < other.minor;
  }

  bool operator <=(Money other) {
    _assertSameCurrency(other);
    return minor <= other.minor;
  }

  bool operator >(Money other) {
    _assertSameCurrency(other);
    return minor > other.minor;
  }

  bool operator >=(Money other) {
    _assertSameCurrency(other);
    return minor >= other.minor;
  }

  Money copyWith({double? amount, Currency? currency}) {
    final nextCurrency = currency ?? this.currency;
    if (amount != null) return Money(amount, nextCurrency);
    return Money.fromMinor(minor, nextCurrency);
  }

  Money convertTo(Currency target) {
    if (target == currency) return this;
    final usd = amount * currency.usdPerUnit;
    return Money(usd / target.usdPerUnit, target);
  }

  Map<String, dynamic> toJson() => {'amount': amount, 'minor': minor, 'currency': currency.code};

  static int _factorOf(Currency currency) {
    var factor = 1;
    for (var index = 0; index < currency.decimals; index++) {
      factor *= 10;
    }
    return factor;
  }

  static int _toMinor(double amount, Currency currency) {
    if (!amount.isFinite) return 0;
    return (amount * _factorOf(currency)).round();
  }

  void _assertSameCurrency(Money other) {
    if (other.currency != currency) {
      throw ArgumentError('Currency mismatch: ${currency.code} and ${other.currency.code}');
    }
  }

  @override
  bool operator ==(Object other) {
    return other is Money && other.minor == minor && other.currency == currency;
  }

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => formatted;
}
