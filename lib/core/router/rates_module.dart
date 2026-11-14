import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/rates/rates_controller.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/router/rates_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/rates/rates_screen.dart';

class RatesModule implements ZolanModule {
  const RatesModule();

  static final GoRoute tabRoute = GoRoute(
    path: RatesRoutes.rates,
    builder: (context, state) => const RatesScreen(),
  );

  @override
  List<RouteBase> get routes => [];

  @override
  void bind() {
    Get.lazyPut(() => RatesController(Get.find<WalletRepository>()), fenix: true);
  }
}
