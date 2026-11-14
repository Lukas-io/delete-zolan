import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/format/zl_amount_entry.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';

abstract final class WalletFormat {
  static String ordinalDate(DateTime value) => ZlFormat.ordinalDate(value);

  static String wholeOrFraction(double value) {
    final isWhole = double.parse(value.toStringAsFixed(2)) == value.roundToDouble();
    return ZlFormat.amount(value, decimals: isWhole ? 0 : 2);
  }

  static String symbolAmount(Money money) => '${money.currency.symbol}${wholeOrFraction(money.amount)}';

  static double parseAmount(String text) => ZlAmountEntry.toDouble(text);

  static String inverseRate(Currency from, Currency to, double rate) {
    final perUnit = rate == 0 ? 0.0 : 1 / rate;
    return '${to.symbol}1 = ${from.symbol}${ZlFormat.amount(perUnit)}';
  }

  static String shortAddress(String address) => ZlFormat.shortAddress(address, edge: 5);

  static String initials(String name) => ZlFormat.initials(name);
}
