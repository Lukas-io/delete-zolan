import 'package:zolan/core/format/money_format.dart';

abstract final class PaymentFormat {
  static String compact(double value) {
    final text = ZlFormat.amount(value);
    final emptyFraction = '${ZlFormat.decimalSeparator()}00';
    return text.endsWith(emptyFraction) ? text.substring(0, text.length - emptyFraction.length) : text;
  }

  static String withSymbol(
    String symbol,
    double value, {
    bool trimmed = false,
  }) {
    return '$symbol${trimmed ? compact(value) : ZlFormat.amount(value)}';
  }

  static String pair(String label, String value) => '$label | $value';

  static String lastFour(String value) =>
      value.length > 4 ? value.substring(value.length - 4) : value;
}
