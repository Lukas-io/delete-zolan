import 'package:zolan/core/router/zl_path.dart';

abstract final class RatesRoutes {
  static const String rates = '/rates';
  static const String calculator = '/rates/:currency';

  static const String currencyParam = 'currency';

  static String calculatorOf(String currencyCode) => ZlPath.of(calculator, {currencyParam: ZlPath.code(currencyCode)});
}
