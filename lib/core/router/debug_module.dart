import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/debug_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/debug/security_switches_screen.dart';

class DebugModule implements ZolanModule {
  const DebugModule();

  @override
  List<RouteBase> get routes => [
    GoRoute(path: DebugRoutes.security, builder: (context, state) => const SecuritySwitchesScreen()),
  ];

  @override
  void bind() {}
}
