import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/router.dart';

abstract final class ZlLockOverlay {
  static bool _isPresented = false;

  static bool get isPresented => _isPresented;

  static void present() {
    if (_isPresented) return;
    _isPresented = true;
    ZolanRouter.popOverlayRoutes();
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(ZolanRouter.router.push<void>(AuthRoutes.lock).whenComplete(() => _isPresented = false));
  }

  static void dismiss() {
    if (!_isPresented) return;
    _isPresented = false;
    ZolanRouter.popLockRoute();
  }
}
