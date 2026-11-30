import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/core/copy/lock_copy.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:zolan/core/validation/zl_password.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/model/account/pin_step.dart';
import 'package:zolan/model/common/zl_field_failure.dart';
import 'package:zolan/model/common/zl_notice.dart';

class SecurityController extends GetxController with WidgetsBindingObserver, ZlNotices {
  SecurityController(this._session, {ZlBiometrics? biometrics}) : _biometrics = biometrics ?? Get.find<ZlBiometrics>();

  static const String _scopeName = 'security_secrets';

  final SessionRepository _session;
  final ZlBiometrics _biometrics;

  final RxBool isBiometricAvailable = false.obs;
  final RxBool isChangingBiometrics = false.obs;

  final RxBool isSavingPassword = false.obs;
  final Rxn<ZlFieldFailure> currentPasswordError = Rxn<ZlFieldFailure>();
  final Rxn<ZlFieldFailure> newPasswordError = Rxn<ZlFieldFailure>();
  final Rxn<ZlFieldFailure> confirmPasswordError = Rxn<ZlFieldFailure>();

  final Rx<PinStep> pinStep = PinStep.current.obs;
  final RxBool isCheckingPin = false.obs;
  final Rxn<ZlFieldFailure> pinError = Rxn<ZlFieldFailure>();
  final RxInt pinErrorCount = 0.obs;
  String _currentPin = '';
  String _createdPin = '';

  RxBool get isBiometricEnabled => _biometrics.isEnabled;

  String get biometricTitle => LockCopy.unlockWith(_biometrics.kind.value.label);

  @override
  void onInit() {
    super.onInit();
    ZlUserScope.register(_scopeName, resetPin);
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
    ZlUserScope.unregister(_scopeName);
    resetPin();
    super.onClose();
  }

  Future<void> refreshBiometrics() async {
    await _biometrics.load();
    isBiometricAvailable.value = await _biometrics.isAvailable() || _biometrics.isEnabled.value;
  }

  // TODO(design): the biometrics switch is hidden, so Face ID unlock only works for users who turned it on earlier
  Future<void> setBiometricUnlock(bool value) async {
    if (isChangingBiometrics.value) return;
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

  void clearPasswordErrors() {
    currentPasswordError.value = null;
    newPasswordError.value = null;
    confirmPasswordError.value = null;
  }

  Future<bool> changePassword({required String current, required String next, required String confirm}) async {
    clearPasswordErrors();
    if (!ZlPassword.meetsMinimum(next)) {
      newPasswordError.value = const ZlFieldFailure(ZlFieldIssue.passwordTooShort);
      return false;
    }
    if (next != confirm) {
      confirmPasswordError.value = const ZlFieldFailure(ZlFieldIssue.passwordMismatch);
      return false;
    }
    isSavingPassword.value = true;
    try {
      await _session.changePassword(current: current, next: next);
      notify(ZlNoticeKind.passwordChanged);
      return true;
    } on ZlApiException catch (error) {
      currentPasswordError.value = ZlFieldFailure.server(error.message);
      return false;
    } finally {
      isSavingPassword.value = false;
    }
  }

  void clearPinError() => pinError.value = null;

  void resetPin() {
    pinStep.value = PinStep.current;
    pinError.value = null;
    isCheckingPin.value = false;
    _currentPin = '';
    _createdPin = '';
  }

  Future<bool> submitPin(String pin) async {
    pinError.value = null;
    switch (pinStep.value) {
      case PinStep.current:
        return _verifyCurrent(pin);
      case PinStep.created:
        _createdPin = pin;
        pinStep.value = PinStep.confirm;
        return false;
      case PinStep.confirm:
        return _confirm(pin);
    }
  }

  void _failPin(ZlFieldFailure failure) {
    pinError.value = failure;
    pinErrorCount.value++;
  }

  Future<bool> _verifyCurrent(String pin) async {
    isCheckingPin.value = true;
    try {
      final isValid = await _session.verifyPin(pin);
      if (!isValid) {
        _failPin(const ZlFieldFailure(ZlFieldIssue.pinIncorrect));
        return false;
      }
      _currentPin = pin;
      pinStep.value = PinStep.created;
      return false;
    } on ZlApiException catch (error) {
      _failPin(ZlFieldFailure.server(error.message));
      return false;
    } finally {
      isCheckingPin.value = false;
    }
  }

  Future<bool> _confirm(String pin) async {
    if (pin != _createdPin) {
      _failPin(const ZlFieldFailure(ZlFieldIssue.pinMismatch));
      return false;
    }
    isCheckingPin.value = true;
    try {
      await _session.changePin(current: _currentPin, next: pin);
      _currentPin = '';
      _createdPin = '';
      notify(ZlNoticeKind.pinChanged);
      return true;
    } on ZlApiException catch (error) {
      _failPin(ZlFieldFailure.server(error.message));
      return false;
    } finally {
      isCheckingPin.value = false;
    }
  }
}
