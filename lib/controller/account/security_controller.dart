import 'package:get/get.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/account/pin_step.dart';

class SecurityController extends GetxController {
  SecurityController(this._session);

  static const int minPasswordLength = 8;

  final SessionRepository _session;

  final RxBool pinLoginEnabled = true.obs;

  final RxBool isSavingPassword = false.obs;
  final RxnString currentPasswordError = RxnString();
  final RxnString newPasswordError = RxnString();
  final RxnString confirmPasswordError = RxnString();

  final Rx<PinStep> pinStep = PinStep.current.obs;
  final RxBool isCheckingPin = false.obs;
  final RxnString pinError = RxnString();
  final RxInt pinErrorCount = 0.obs;
  String _currentPin = '';
  String _createdPin = '';

  void setPinLogin(bool value) => pinLoginEnabled.value = value;

  void clearPasswordErrors() {
    currentPasswordError.value = null;
    newPasswordError.value = null;
    confirmPasswordError.value = null;
  }

  Future<bool> changePassword({required String current, required String next, required String confirm}) async {
    clearPasswordErrors();
    if (next.length < minPasswordLength) {
      newPasswordError.value = AccountCopy.passwordTooShort;
      return false;
    }
    if (next != confirm) {
      confirmPasswordError.value = AccountCopy.passwordMismatch;
      return false;
    }
    isSavingPassword.value = true;
    try {
      await _session.changePassword(current: current, next: next);
      ZlToast.success(AccountCopy.passwordChanged);
      return true;
    } on ZlApiException catch (error) {
      currentPasswordError.value = error.message;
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

  void _failPin(String message) {
    pinError.value = message;
    pinErrorCount.value++;
  }

  Future<bool> _verifyCurrent(String pin) async {
    isCheckingPin.value = true;
    try {
      final isValid = await _session.verifyPin(pin);
      if (!isValid) {
        _failPin(AccountCopy.pinIncorrect);
        return false;
      }
      _currentPin = pin;
      pinStep.value = PinStep.created;
      return false;
    } on ZlApiException catch (error) {
      _failPin(error.message);
      return false;
    } finally {
      isCheckingPin.value = false;
    }
  }

  Future<bool> _confirm(String pin) async {
    if (pin != _createdPin) {
      _failPin(AccountCopy.pinMismatch);
      return false;
    }
    isCheckingPin.value = true;
    try {
      await _session.changePin(current: _currentPin, next: pin);
      ZlToast.success(AccountCopy.pinChanged);
      return true;
    } on ZlApiException catch (error) {
      _failPin(error.message);
      return false;
    } finally {
      isCheckingPin.value = false;
    }
  }
}
