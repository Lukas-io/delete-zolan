import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/log/zl_log.dart';
import 'package:zolan/core/security/zl_pin_login.dart';
import 'package:zolan/core/services/zl_remote_config.dart';

abstract final class ZlLockPolicy {
  static Duration get lockTimeout => ZlRemoteConfig.to.timings.lockTimeout;
  static Duration get externalLinkPause => ZlRemoteConfig.to.timings.externalLinkPause;
  static const Duration biometricPromptPause = Duration(minutes: 1);
  static const bool biometricUnlockDefault = false;
  static const bool offersBiometricAfterSignIn = true;

  static Duration get effectiveTimeout => kDebugMode ? MockSwitches.lockTimeout.value : lockTimeout;
}

class ZlAppLock extends GetxService with WidgetsBindingObserver {
  ZlAppLock(this._session, this._pinLogin);

  static const MethodChannel _channel = MethodChannel('zolan/app_lock');
  static const Duration _lockSurfaceWait = Duration(milliseconds: 1200);

  final SessionController _session;
  final ZlPinLogin _pinLogin;

  DateTime? _backgroundedAt;
  DateTime? _pausedUntil;
  bool _isDeliberateExit = false;
  bool _isResuming = false;
  Completer<void>? _lockSurfacePainted;

  static ZlAppLock? get _instance => Get.isRegistered<ZlAppLock>() ? Get.find<ZlAppLock>() : null;

  static void pauseFor(Duration duration) => _instance?._pausedUntil = DateTime.now().add(duration);

  static void endPause() => _instance?._pausedUntil = null;

  static void lockSurfacePainted() {
    final painted = _instance?._lockSurfacePainted;
    if (painted != null && !painted.isCompleted) painted.complete();
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_invoke('holdCoverOnResume'));
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _enterBackground();
      case AppLifecycleState.resumed:
        unawaited(_resume());
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  void _enterBackground() {
    if (_backgroundedAt != null) return;
    _backgroundedAt = DateTime.now();
    final pausedUntil = _pausedUntil;
    _isDeliberateExit = pausedUntil != null && DateTime.now().isBefore(pausedUntil);
    _pausedUntil = null;
  }

  Future<void> _resume() async {
    if (_isResuming) return;
    _isResuming = true;
    try {
      final leftAt = _backgroundedAt;
      _backgroundedAt = null;
      final shouldLock = leftAt != null && !_isDeliberateExit && _session.isSignedIn && _hasExpired(leftAt);
      _isDeliberateExit = false;
      if (shouldLock && _pinLogin.isEnabled.value) {
        await _lockAndWaitForSurface();
      } else if (shouldLock) {
        await _session.requirePasswordLogin();
      }
      await _invoke('releaseCover');
    } finally {
      _isResuming = false;
    }
  }

  bool _hasExpired(DateTime leftAt) {
    final away = DateTime.now().difference(leftAt);
    return away.isNegative || away >= ZlLockPolicy.effectiveTimeout;
  }

  Future<void> _lockAndWaitForSurface() async {
    final painted = Completer<void>();
    _lockSurfacePainted = painted;
    _session.lock();
    await painted.future.timeout(_lockSurfaceWait, onTimeout: () {});
    _lockSurfacePainted = null;
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _invoke(String method) async {
    try {
      await _channel.invokeMethod<void>(method, {'enabled': true});
    } on PlatformException catch (error) {
      ZlLog.warn('app_lock.call_failed', {'method': method, 'platformCode': error.code});
    } on MissingPluginException {
      ZlLog.warn('app_lock.channel_missing', {'method': method});
    }
  }
}
