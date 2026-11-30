import 'package:intl/intl.dart';
import 'package:zolan/core/format/zl_phone_format.dart';
import 'package:zolan/core/locale/zl_locale.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';

abstract final class ZlFormat {
  static String amount(double value, {int decimals = 2}) {
    final format = NumberFormat.decimalPatternDigits(locale: ZlLocale.tag, decimalDigits: decimals);
    final text = format.format(value.abs());
    final isZeroAfterRounding = double.parse(value.abs().toStringAsFixed(decimals)) == 0;
    return value < 0 && !isZeroAfterRounding ? '-$text' : text;
  }

  static String money(Money value, {bool showCode = false}) {
    final body = amount(value.abs().amount, decimals: Currency.displayDecimals);
    final sign = value.isNegative ? '-' : '';
    final suffix = showCode ? ' ${value.currency.code}' : '';
    return '$sign${value.currency.symbol}$body$suffix';
  }

  static String plain(Money value) {
    return amount(value.amount, decimals: Currency.displayDecimals);
  }

  static String compact(double value) {
    final absolute = value.abs();
    final sign = value < 0 ? '-' : '';
    if (absolute >= 1000000000) {
      return '$sign${_trim(absolute / 1000000000)}B';
    }
    if (absolute >= 1000000) return '$sign${_trim(absolute / 1000000)}M';
    if (absolute >= 1000) return '$sign${_trim(absolute / 1000)}K';
    return '$sign${_trim(absolute)}';
  }

  static String signedMoney(Money value, {bool credit = true}) {
    final sign = credit ? '+' : '-';
    return '$sign${money(value.abs())}';
  }

  static String rate(double value) {
    final decimals = value >= 100
        ? 2
        : value >= 1
        ? 4
        : value >= 0.01
        ? 4
        : 6;
    return amount(value, decimals: decimals);
  }

  static String date(DateTime value) {
    return _dateFormat('d MMM yyyy', DateFormat.yMMMd).format(value);
  }

  static String time(DateTime value) {
    return _dateFormat('h:mm a', DateFormat.jm).format(value);
  }

  static String dateTime(DateTime value) {
    return _dateFormat('d MMM yyyy, h:mm a', (tag) => DateFormat.yMMMd(tag).add_jm()).format(value);
  }

  static String monthYearShort(DateTime value) {
    return _dateFormat('MMM yyyy', DateFormat.yMMM).format(value);
  }

  static String numericDate(DateTime value) {
    return _dateFormat('dd-MM-yyyy', DateFormat.yMd).format(value);
  }

  static String ordinalDate(DateTime value) {
    if (!ZlLocale.isEnglish) return date(value);
    return '${value.day}${_ordinalSuffix(value.day)} ${monthYearShort(value)}';
  }

  static String ordinalDateTime(DateTime value) => '${ordinalDate(value)}, ${time(value)}';

  static String wholeOrFraction(double value) {
    final isWhole = double.parse(value.toStringAsFixed(2)) == value.roundToDouble();
    return amount(value, decimals: isWhole ? 0 : 2);
  }

  static String symbolAmount(Money value) => '${value.currency.symbol}${wholeOrFraction(value.amount)}';

  static String inverseRate(Currency from, Currency to, double rate) {
    final perUnit = rate == 0 ? 0.0 : 1 / rate;
    return '${to.symbol}1 = ${from.symbol}${amount(perUnit)}';
  }

  static String relativeDay(DateTime value, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final day = DateTime(value.year, value.month, value.day);
    final difference = today.difference(day).inDays;
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    return date(value);
  }

  static String maskedAccount(String number, {int visible = 4}) {
    final digits = number.replaceAll(RegExp(r'\s'), '');
    if (digits.length <= visible) return digits;
    return '•••• ${digits.substring(digits.length - visible)}';
  }

  static String shortAddress(String address, {int edge = 6}) {
    if (address.length <= edge * 2 + 3) return address;
    return '${address.substring(0, edge)}...${address.substring(address.length - edge)}';
  }

  static String phone(String dialCode, String number) {
    final dial = dialCode.startsWith('+') ? dialCode : '+$dialCode';
    final formatted = ZlPhoneFormat.format(number, dial);
    return formatted.isEmpty ? dial : '$dial $formatted';
  }

  static String initials(String name, {int max = 2}) {
    final parts = name.trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty).toList();
    if (parts.isEmpty) return '';
    final letters = parts.length == 1 ? parts.first[0] : parts.take(max).map((part) => part[0]).join();
    return letters.toUpperCase();
  }

  static String decimalSeparator() => NumberFormat.decimalPattern(ZlLocale.tag).symbols.DECIMAL_SEP;

  static String groupSeparator() => NumberFormat.decimalPattern(ZlLocale.tag).symbols.GROUP_SEP;

  static DateFormat _dateFormat(String designPattern, DateFormat Function(String tag) localized) {
    final tag = ZlLocale.tag;
    return ZlLocale.isEnglish ? DateFormat(designPattern, tag) : localized(tag);
  }

  static String _ordinalSuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    return switch (day % 10) {
      1 => 'st',
      2 => 'nd',
      3 => 'rd',
      _ => 'th',
    };
  }

  static String _localized(String plain) => plain.replaceFirst('.', decimalSeparator());

  static String _trim(double value) {
    final text = value.toStringAsFixed(1);
    return _localized(text.endsWith('.0') ? text.substring(0, text.length - 2) : text);
  }
}
