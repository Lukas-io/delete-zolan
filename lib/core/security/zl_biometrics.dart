import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/log/zl_log.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';

enum ZlBiometricKind {
  face,
  fingerprint,
  generic;

  String get label {
    final isIos = defaultTargetPlatform == TargetPlatform.iOS;
    return switch (this) {
      face => isIos ? ZlL10n.strings.lockFaceId : ZlL10n.strings.lockFaceUnlock,
      fingerprint => isIos ? ZlL10n.strings.lockTouchId : ZlL10n.strings.lockFingerprint,
      generic => ZlL10n.strings.lockBiometrics,
    };
  }
}

class ZlBiometrics extends GetxService {
  ZlBiometrics(this._store, ZlSessionHub hub, {LocalAuthentication? auth}) : _auth = auth ?? LocalAuthentication() {
    hub.register(_teardownName, (_) => disable());
  }

  static const String _teardownName = 'biometrics';
  static const String _enabledKey = 'zl_biometric_unlock';

  final ZlSecureStore _store;
  final LocalAuthentication _auth;

  final RxBool isEnabled = ZlLockPolicy.biometricUnlockDefault.obs;
  final Rx<ZlBiometricKind> kind = ZlBiometricKind.generic.obs;

  Future<void>? _loading;

  Future<void> load() => _loading ??= _readEnabled();

  Future<void> _readEnabled() async {
    final stored = await _store.read(_enabledKey);
    isEnabled.value = (stored ?? '').isNotEmpty;
  }

  Future<bool> isAvailable() async {
    if (kDebugMode && MockSwitches.biometrics.value == MockBiometrics.unavailable) return false;
    try {
      final enrolled = await _enrolled();
      if (enrolled.isEmpty) return false;
      kind.value = _kindOf(enrolled);
      return true;
    } catch (error) {
      ZlLog.warn('biometrics.availability_failed', {'type': error.runtimeType.toString()});
      return false;
    }
  }

  Future<bool> isUsable() async {
    await load();
    if (!isEnabled.value) return false;
    if (kDebugMode && MockSwitches.biometrics.value == MockBiometrics.changed) {
      await disable();
      return false;
    }
    final enrolled = await _enrolledOrNull();
    if (enrolled == null) return false;
    if (enrolled.isEmpty || await _read() != _signature(enrolled)) {
      await disable();
      return false;
    }
    kind.value = _kindOf(enrolled);
    return true;
  }

  Future<bool> authenticate(String reason) async {
    ZlAppLock.pauseFor(ZlLockPolicy.biometricPromptPause);
    try {
      return await _auth.authenticate(localizedReason: reason, biometricOnly: true, persistAcrossBackgrounding: false);
    } on LocalAuthException catch (error) {
      ZlLog.warn('biometrics.authenticate_failed', {'code': error.code.name});
      return false;
    } catch (error) {
      ZlLog.warn('biometrics.authenticate_failed', {'type': error.runtimeType.toString()});
      return false;
    } finally {
      ZlAppLock.endPause();
    }
  }

  Future<bool> enable() async {
    await load();
    if (!await isAvailable()) return false;
    if (!await authenticate(ZlL10n.strings.lockEnableReason)) return false;
    final enrolled = await _enrolledOrNull();
    if (enrolled == null || enrolled.isEmpty) return false;
    await _store.write(_enabledKey, _signature(enrolled));
    isEnabled.value = true;
    return true;
  }

  Future<void> disable() async {
    isEnabled.value = false;
    await _store.delete(_enabledKey);
  }

  Future<List<BiometricType>> _enrolled() => _auth.getAvailableBiometrics();

  Future<List<BiometricType>?> _enrolledOrNull() async {
    try {
      return await _enrolled();
    } catch (error) {
      ZlLog.warn('biometrics.enrolled_read_failed', {'type': error.runtimeType.toString()});
      return null;
    }
  }

  Future<String?> _read() => _store.read(_enabledKey);

  static String _signature(List<BiometricType> types) => (types.map((type) => type.name).toList()..sort()).join(',');

  static ZlBiometricKind _kindOf(List<BiometricType> types) {
    if (types.contains(BiometricType.face)) return ZlBiometricKind.face;
    if (types.contains(BiometricType.fingerprint)) return ZlBiometricKind.fingerprint;
    return ZlBiometricKind.generic;
  }
}
