import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/view/auth/login_pin_screen.dart';

abstract final class ZlLockOverlay {
  static Route<void>? _route;

  static bool get isPresented => _route != null;

  static void present(GlobalKey<NavigatorState> navigatorKey) {
    final navigator = navigatorKey.currentState;
    if (navigator == null || _route != null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final route = PageRouteBuilder<void>(
      settings: const RouteSettings(name: AuthRoutes.loginPin),
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, animation, secondaryAnimation) =>
          const PopScope(canPop: false, child: LoginPinScreen(isOverlay: true)),
    );
    _route = route;
    unawaited(
      navigator.push(route).whenComplete(() {
        if (identical(_route, route)) _route = null;
      }),
    );
  }

  static void dismiss() {
    final route = _route;
    _route = null;
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
  }
}
