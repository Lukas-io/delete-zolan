import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/common_routes.dart';
import 'package:zolan/core/router/debug_routes.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/lock_overlay.dart';
import 'package:zolan/core/router/modules.dart';
import 'package:zolan/core/router/route_depth.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/core/router/zl_path.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

abstract final class ZolanRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    observers: zlNavigatorObservers(),
    initialLocation: launchLocation(),
    refreshListenable: _SessionRefresh(Get.find<SessionController>()),
    redirect: _redirect,
    routes: [for (final module in zolanModules) ...module.routes],
  );

  static const String _fromKey = 'from';

  static const Set<String> _recoveryPaths = {
    AuthRoutes.forgotEmail,
    AuthRoutes.forgotOtp,
    AuthRoutes.forgotNewPassword,
    AuthRoutes.forgotSuccess,
  };

  static const Set<String> _publicPaths = {
    AuthRoutes.onboarding,
    AuthRoutes.accountType,
    AuthRoutes.login,
    AuthRoutes.loginCode,
    AuthRoutes.signup,
    AuthRoutes.signupSuccess,
    AuthRoutes.signupNotifications,
    ..._recoveryPaths,
  };

  static const Set<String> _legalPaths = {AccountRoutes.terms, AccountRoutes.privacy, AccountRoutes.support};

  static String launchLocation() => switch (Get.find<SessionController>().status.value) {
    AuthStatus.onboardingRequired || AuthStatus.unknown => AuthRoutes.onboarding,
    AuthStatus.signedOut => AuthRoutes.login,
    AuthStatus.locked => AuthRoutes.loginPin,
    AuthStatus.signedIn => HomeRoutes.home,
  };

  static String? _redirect(BuildContext context, GoRouterState state) {
    final target = _redirectTarget(state);
    if (target != null) ZlNav.markGo();
    return target;
  }

  static String? _redirectTarget(GoRouterState state) {
    final path = state.uri.path;
    if (path == DebugRoutes.security) return null;
    return switch (Get.find<SessionController>().status.value) {
      AuthStatus.unknown => AuthRoutes.onboarding,
      AuthStatus.onboardingRequired =>
        _publicPaths.contains(path) || _legalPaths.contains(path) ? null : AuthRoutes.onboarding,
      AuthStatus.signedOut => _publicPaths.contains(path) || _legalPaths.contains(path) ? null : AuthRoutes.login,
      AuthStatus.locked => ZlLockOverlay.isPresented ? _lockedOverlayTarget(path) : _lockedTarget(state),
      AuthStatus.signedIn => _signedInTarget(state),
    };
  }

  static String? _lockedOverlayTarget(String path) {
    final isAuthPath = _publicPaths.contains(path) && !_recoveryPaths.contains(path);
    return isAuthPath ? HomeRoutes.home : null;
  }

  static String? _lockedTarget(GoRouterState state) {
    final path = state.uri.path;
    if (path == AuthRoutes.loginPin || _recoveryPaths.contains(path)) return null;
    final isAuthPath = _publicPaths.contains(path);
    final from = isAuthPath ? null : state.uri.toString();
    return ZlPath.withQuery(AuthRoutes.loginPin, {_fromKey: from});
  }

  static String? _signedInTarget(GoRouterState state) {
    final path = state.uri.path;
    if (path == AuthRoutes.loginPin) return returnTarget(state.uri.queryParameters[_fromKey]);
    if (path == AuthRoutes.login || path == AuthRoutes.onboarding || path == AuthRoutes.lock) return HomeRoutes.home;
    return null;
  }

  static void popOverlayRoutes() {
    var top = _topRoute;
    while (top != null && _isOverlay(top)) {
      if (top.settings is Page<Object?>) ZlNav.markGo();
      router.pop();
      final next = _topRoute;
      if (identical(next, top)) return;
      top = next;
    }
  }

  static void popLockRoute() {
    if (_topRoute?.settings.name == AuthRoutes.lock) router.pop();
  }

  static Route<dynamic>? get _topRoute {
    Route<dynamic>? top;
    rootNavigatorKey.currentState?.popUntil((route) {
      top = route;
      return true;
    });
    return top;
  }

  static bool _isOverlay(Route<dynamic> route) {
    return route.settings is! Page<Object?> || route.settings.name == CommonRoutes.pinSheet;
  }

  static String returnTarget(String? from) {
    if (from == null || !from.startsWith('/') || from.startsWith('//')) return HomeRoutes.home;
    final path = Uri.tryParse(from)?.path;
    if (path == null || path == AuthRoutes.loginPin || path == AuthRoutes.lock || _publicPaths.contains(path)) {
      return HomeRoutes.home;
    }
    return from;
  }
}

class _SessionRefresh extends ChangeNotifier {
  _SessionRefresh(SessionController session) : _status = session.status.value {
    _worker = ever<AuthStatus>(session.status, _onStatus);
  }

  late final Worker _worker;
  AuthStatus _status;

  void _onStatus(AuthStatus status) {
    final previous = _status;
    _status = status;
    final isLocking = status == AuthStatus.locked && previous == AuthStatus.signedIn;
    if (isLocking) {
      ZlLockOverlay.present();
    } else if (status == AuthStatus.signedOut && ZlLockOverlay.isPresented) {
      ZlNav.markGo();
    } else if (status == AuthStatus.signedOut || status == AuthStatus.locked) {
      ZlLockOverlay.dismiss();
      ZolanRouter.popOverlayRoutes();
    }
    if (status == AuthStatus.signedIn) ZlLockOverlay.dismiss();
    notifyListeners();
  }

  @override
  void dispose() {
    _worker.dispose();
    super.dispose();
  }
}
