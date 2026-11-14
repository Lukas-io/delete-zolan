import 'package:flutter/services.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';

abstract final class WalletFormat {
  static const List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

  static String ordinalDate(DateTime value) {
    return '${value.day}${_suffix(value.day)} ${_months[value.month - 1]} ${value.year}';
  }

  static String _suffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    return switch (day % 10) {
      1 => 'st',
      2 => 'nd',
      3 => 'rd',
      _ => 'th',
    };
  }

  static String wholeOrFraction(double value) {
    final isWhole = double.parse(value.toStringAsFixed(2)) == value.roundToDouble();
    return ZlFormat.amount(value, decimals: isWhole ? 0 : 2);
  }

  static String symbolAmount(Money money) => '${money.currency.symbol}${wholeOrFraction(money.amount)}';

  static double parseAmount(String text) => double.tryParse(text.replaceAll(',', '')) ?? 0;

  static String inverseRate(Currency from, Currency to, double rate) {
    final perUnit = rate == 0 ? 0.0 : 1 / rate;
    return '${to.symbol}1 = ${from.symbol}${ZlFormat.amount(perUnit)}';
  }

  static String shortAddress(String address) => ZlFormat.shortAddress(address, edge: 5);

  static String initials(String name) => ZlFormat.initials(name);
}

class GroupedAmountFormatter extends TextInputFormatter {
  const GroupedAmountFormatter({this.maxDecimals = 2, this.maxIntegerDigits = 12});

  final int maxDecimals;
  final int maxIntegerDigits;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final cleaned = newValue.text.replaceAll(RegExp(r'[^0-9.]'), '');
    final dot = cleaned.indexOf('.');
    var integer = dot < 0 ? cleaned : cleaned.substring(0, dot);
    var fraction = dot < 0 ? null : cleaned.substring(dot + 1).replaceAll('.', '');
    if (integer.length > maxIntegerDigits) integer = integer.substring(0, maxIntegerDigits);
    if (fraction != null && fraction.length > maxDecimals) fraction = fraction.substring(0, maxDecimals);
    integer = integer.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    final grouped = _group(integer);
    final text = fraction == null ? grouped : '${grouped.isEmpty ? '0' : grouped}.$fraction';
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }

  String _group(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
