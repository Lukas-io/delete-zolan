import 'package:intl/intl.dart';
import 'package:zolan/core/locale/zl_locale.dart';

abstract final class ZlNumbers {
  static String grouped(int value) => NumberFormat.decimalPattern(ZlLocale.tag).format(value);
}
