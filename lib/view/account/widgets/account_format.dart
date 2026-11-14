import 'package:intl/intl.dart';

abstract final class AccountFormat {
  static const String _locale = 'en_US';

  static String ordinalDate(DateTime value) {
    final rest = DateFormat('MMM yyyy', _locale).format(value);
    return '${value.day}${_suffix(value.day)} $rest';
  }

  static String fieldDate(DateTime value) => DateFormat('dd-MM-yyyy', _locale).format(value);

  static String _suffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
    return switch (day % 10) {
      1 => 'st',
      2 => 'nd',
      3 => 'rd',
      _ => 'th',
    };
  }
}
