import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/modules.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

abstract final class ZolanRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AuthRoutes.splash,
    routes: [for (final module in zolanModules) ...module.routes],
  );
}
