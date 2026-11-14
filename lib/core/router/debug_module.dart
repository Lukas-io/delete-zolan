import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/debug_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/debug/security_switches_screen.dart';
import 'package:zolan/core/router/zl_nav.dart';

class DebugModule implements ZolanModule {
  const DebugModule();

  @override
  List<RouteBase> get routes => [
    ZlRoute(path: DebugRoutes.security, builder: (context, state) => const SecuritySwitchesScreen()),
  ];

  @override
  void bind() {}
}
