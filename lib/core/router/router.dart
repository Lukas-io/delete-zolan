import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/debug_routes.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/lock_overlay.dart';
import 'package:zolan/core/router/modules.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

abstract final class ZolanRouter {
  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AuthRoutes.splash,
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
    AuthRoutes.login,
    AuthRoutes.signupDetails,
    AuthRoutes.signupPhone,
    AuthRoutes.signupEmail,
    AuthRoutes.signupOtp,
    AuthRoutes.signupPassword,
    AuthRoutes.signupPin,
    AuthRoutes.signupPinConfirm,
    AuthRoutes.signupSuccess,
    ..._recoveryPaths,
  };

  static const Set<String> _legalPaths = {AccountRoutes.terms, AccountRoutes.privacy};

  static String? _redirect(BuildContext context, GoRouterState state) {
    final path = state.uri.path;
    if (path == AuthRoutes.splash || path == DebugRoutes.security) return null;
    return switch (Get.find<SessionController>().status.value) {
      AuthStatus.unknown => AuthRoutes.splash,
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
    return Uri(path: AuthRoutes.loginPin, queryParameters: from == null ? null : {_fromKey: from}).toString();
  }

  static String? _signedInTarget(GoRouterState state) {
    final path = state.uri.path;
    if (path == AuthRoutes.loginPin) return returnTarget(state.uri.queryParameters[_fromKey]);
    if (path == AuthRoutes.login || path == AuthRoutes.onboarding) return HomeRoutes.home;
    return null;
  }

  static String returnTarget(String? from) {
    if (from == null || !from.startsWith('/') || from.startsWith('//')) return HomeRoutes.home;
    final path = Uri.tryParse(from)?.path;
    if (path == null || path == AuthRoutes.splash || path == AuthRoutes.loginPin || _publicPaths.contains(path)) {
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
    if (status == AuthStatus.signedOut || status == AuthStatus.locked) _dismissOverlays();
    if (status == AuthStatus.locked && previous == AuthStatus.signedIn) ZlLockOverlay.present(rootNavigatorKey);
    if (status == AuthStatus.signedIn) ZlLockOverlay.dismiss();
    notifyListeners();
  }

  void _dismissOverlays() {
    ZlLockOverlay.dismiss();
    rootNavigatorKey.currentState?.popUntil((route) => route.settings is Page<Object?>);
  }

  @override
  void dispose() {
    _worker.dispose();
    super.dispose();
  }
}
