import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/debug_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/debug/security_switches_screen.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/controller/debug/debug_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/wallet_repository.dart';

class DebugModule implements ZolanModule {
  const DebugModule();

  @override
  List<RouteBase> get routes => [
    ZlRoute(path: DebugRoutes.security, builder: (context, state) => const SecuritySwitchesScreen()),
  ];

  @override
  void bind() {
    Get.lazyPut(() => DebugController(Get.find<WalletRepository>(), Get.find<WalletController>()));
  }
}
