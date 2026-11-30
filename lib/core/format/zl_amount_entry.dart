import 'package:flutter/services.dart';
import 'package:zolan/core/format/money_format.dart';

abstract final class ZlAmountEntry {
  static String get decimalSeparator => ZlFormat.decimalSeparator();

  static String get groupSeparator => ZlFormat.groupSeparator();

  static String canonical(String text) {
    final decimal = decimalSeparator;
    final bare = text.replaceAll(RegExp(r'\s'), '').replaceAll(groupSeparator, '');
    return decimal == '.' ? bare : bare.replaceAll(decimal, '.');
  }

  static double toDouble(String text) => double.tryParse(canonical(text)) ?? 0;
}

class ZlAmountFormatter extends TextInputFormatter {
  const ZlAmountFormatter({this.maxDecimals = 2, this.maxIntegerDigits = 12, this.grouped = true});

  final int maxDecimals;
  final int maxIntegerDigits;
  final bool grouped;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final decimal = ZlAmountEntry.decimalSeparator;
    final typed = _withLocaleDecimal(oldValue, newValue, decimal);
    final decimalAt = typed.indexOf(decimal);
    final wholeSource = decimalAt < 0 ? typed : typed.substring(0, decimalAt);
    final fractionSource = decimalAt < 0 || maxDecimals == 0 ? null : typed.substring(decimalAt + decimal.length);
    var integer = _digits(wholeSource);
    if (integer.length > maxIntegerDigits) integer = integer.substring(0, maxIntegerDigits);
    integer = integer.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    var fraction = fractionSource == null ? null : _digits(fractionSource);
    if (fraction != null && fraction.length > maxDecimals) fraction = fraction.substring(0, maxDecimals);
    final whole = grouped ? _group(integer) : integer;
    final text = fraction == null ? whole : '${whole.isEmpty ? '0' : whole}$decimal$fraction';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  String _withLocaleDecimal(TextEditingValue oldValue, TextEditingValue newValue, String decimal) {
    if (decimal == '.') return newValue.text;
    final offset = newValue.selection.baseOffset;
    final isSingleKey =
        newValue.selection.isCollapsed &&
        newValue.text.length == oldValue.text.length + 1 &&
        offset > 0 &&
        newValue.text[offset - 1] == '.';
    return isSingleKey ? newValue.text.replaceRange(offset - 1, offset, decimal) : newValue.text;
  }

  String _digits(String source) => source.replaceAll(RegExp(r'\D'), '');

  String _group(String digits) {
    final separator = ZlAmountEntry.groupSeparator;
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(separator);
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }
}
