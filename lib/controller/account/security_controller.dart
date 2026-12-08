import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/core/security/zl_pin_login.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';

class SecurityController extends GetxController with WidgetsBindingObserver, ZlNotices {
  SecurityController({ZlBiometrics? biometrics, ZlPinLogin? pinLogin, SessionRepository? sessions})
    : _biometrics = biometrics ?? Get.find<ZlBiometrics>(),
      _pinLogin = pinLogin ?? Get.find<ZlPinLogin>(),
      _sessions = sessions ?? Get.find<SessionRepository>();

  final ZlBiometrics _biometrics;
  final ZlPinLogin _pinLogin;
  final SessionRepository _sessions;

  final RxBool isBiometricAvailable = false.obs;
  final RxBool isChangingBiometrics = false.obs;
  final RxBool isChangingPinLogin = false.obs;

  RxBool get isBiometricEnabled => _biometrics.isEnabled;

  RxBool get isPinLoginEnabled => _pinLogin.isEnabled;

  ZlBiometricKind get biometricKind => _biometrics.kind.value;

  String get biometricTitle => ZlL10n.strings.lockLogInWith(_biometrics.kind.value.label);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    unawaited(refreshBiometrics());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refreshBiometrics());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  Future<void> refreshBiometrics() async {
    await Future.wait([_biometrics.load(), _pinLogin.load()]);
    isBiometricAvailable.value = await _biometrics.isAvailable() || _biometrics.isEnabled.value;
  }

  Future<bool> confirmPin(String pin) async {
    try {
      return await _sessions.verifyPin(pin);
    } on ZlApiException {
      return false;
    }
  }

  Future<void> setPinLogin(bool value) async {
    if (isChangingPinLogin.value) return;
    isChangingPinLogin.value = true;
    try {
      await (value ? _pinLogin.enable() : _pinLogin.disable());
    } finally {
      isChangingPinLogin.value = false;
    }
  }

  Future<void> setBiometricUnlock(bool value) async {
    if (isChangingBiometrics.value || !_pinLogin.isEnabled.value) return;
    isChangingBiometrics.value = true;
    try {
      if (!value) {
        await _biometrics.disable();
        return;
      }
      if (!await _biometrics.enable()) notify(ZlNoticeKind.biometricEnableFailed);
    } finally {
      isChangingBiometrics.value = false;
    }
  }
}
