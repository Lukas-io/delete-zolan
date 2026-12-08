import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/rates/rates_controller.dart';
import 'package:zolan/core/data/rates_repository.dart';
import 'package:zolan/core/data/mock_rates_repository.dart';
import 'package:zolan/core/router/rates_routes.dart';
import 'package:zolan/core/router/router.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/rates/rate_calculator_screen.dart';
import 'package:zolan/view/rates/rates_screen.dart';

class RatesModule implements ZolanModule {
  const RatesModule();

  static final GoRoute tabRoute = GoRoute(path: RatesRoutes.rates, builder: (context, state) => const RatesScreen());

  @override
  List<RouteBase> get routes => [
    ZlRoute(
      path: RatesRoutes.calculator,
      parentNavigatorKey: rootNavigatorKey,
      builder: (context, state) => RateCalculatorScreen(currencyCode: state.pathParameters[RatesRoutes.currencyParam]!),
    ),
  ];

  @override
  void bind() {
    Get.lazyPut<RatesRepository>(MockRatesRepository.new, fenix: true);
    Get.lazyPut(() => RatesController(Get.find<RatesRepository>()), fenix: true);
  }
}
