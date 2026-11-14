import 'package:zolan/core/format/money_format.dart';

abstract final class AccountFormat {
  static String ordinalDate(DateTime value) => ZlFormat.ordinalDate(value);

  static String fieldDate(DateTime value) => ZlFormat.numericDate(value);
}
