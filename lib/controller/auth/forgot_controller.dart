import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/copy/auth_forgot_copy.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:zolan/model/common/load_state.dart';

class ForgotController extends GetxController {
  ForgotController(this._repository);

  static const int resendWindowSeconds = 30;
  static const int minPasswordLength = 8;
  static const int codeLength = 6;
  static const String _scopeName = 'forgot';

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  final SessionRepository _repository;

  final RxString email = ''.obs;
  final RxString password = ''.obs;
  final RxString confirmPassword = ''.obs;
  final Rxn<String> emailError = Rxn<String>();
  final Rxn<String> otpError = Rxn<String>();
  final RxBool isEmailTouched = false.obs;
  final Rxn<String> resetError = Rxn<String>();
  final Rx<LoadState> requestState = LoadState.idle.obs;
  final Rx<LoadState> verifyState = LoadState.idle.obs;
  final Rx<LoadState> resetState = LoadState.idle.obs;
  final RxInt resendRemaining = 0.obs;
  final RxBool isResending = false.obs;

  String _code = '';
  Timer? _timer;

  bool get isEmailValid => _emailPattern.hasMatch(email.value);

  String? get shownEmailError {
    if (emailError.value != null) return emailError.value;
    if (isEmailTouched.value && email.value.isNotEmpty && !isEmailValid) return AuthForgotCopy.emailInvalid;
    return null;
  }

  bool get canRequest => isEmailValid && emailError.value == null && requestState.value != LoadState.loading;

  bool get isPasswordLongEnough => password.value.length >= minPasswordLength;

  bool get passwordsMatch => password.value == confirmPassword.value;

  bool get showsPasswordTooShort => confirmPassword.value.isNotEmpty && !isPasswordLongEnough;

  bool get showsMismatch =>
      isPasswordLongEnough && confirmPassword.value.length >= password.value.length && !passwordsMatch;

  bool get canReset =>
      isPasswordLongEnough &&
      confirmPassword.value.isNotEmpty &&
      passwordsMatch &&
      resetState.value != LoadState.loading;

  bool get isCountingDown => resendRemaining.value > 0;

  @override
  void onInit() {
    super.onInit();
    ZlUserScope.register(_scopeName, begin);
  }

  void clearSecrets() {
    _code = '';
    password.value = '';
    confirmPassword.value = '';
  }

  void begin() {
    _timer?.cancel();
    _code = '';
    email.value = '';
    password.value = '';
    confirmPassword.value = '';
    emailError.value = null;
    isEmailTouched.value = false;
    otpError.value = null;
    resetError.value = null;
    requestState.value = LoadState.idle;
    verifyState.value = LoadState.idle;
    resetState.value = LoadState.idle;
    resendRemaining.value = 0;
  }

  void touchEmail() => isEmailTouched.value = true;

  void emailChanged(String value) {
    email.value = value.trim();
    emailError.value = null;
  }

  void codeChanged(String value) {
    otpError.value = null;
  }

  void passwordChanged(String value) {
    password.value = value;
    resetError.value = null;
  }

  void confirmPasswordChanged(String value) {
    confirmPassword.value = value;
    resetError.value = null;
  }

  Future<bool> requestCode() async {
    if (!canRequest) return false;
    requestState.value = LoadState.loading;
    try {
      await _repository.requestPasswordReset(email.value);
      requestState.value = LoadState.loaded;
      _startCountdown();
      return true;
    } on ZlApiException {
      emailError.value = AuthForgotCopy.emailInvalid;
      requestState.value = LoadState.failed;
      return false;
    }
  }

  Future<bool> verifyCode(String code) async {
    if (verifyState.value == LoadState.loading) return false;
    verifyState.value = LoadState.loading;
    otpError.value = null;
    final isValid = await _repository.verifyOtp(destination: email.value, code: code);
    if (isValid) {
      _code = code;
      verifyState.value = LoadState.loaded;
      return true;
    }
    otpError.value = AuthForgotCopy.otpIncorrect;
    verifyState.value = LoadState.failed;
    return false;
  }

  Future<({bool sent, String message})?> resendCode() async {
    if (isCountingDown || isResending.value) return null;
    isResending.value = true;
    otpError.value = null;
    try {
      await _repository.requestPasswordReset(email.value);
      _startCountdown();
      return (sent: true, message: AuthForgotCopy.resendSent);
    } on ZlApiException catch (error) {
      return (sent: false, message: error.message);
    } finally {
      isResending.value = false;
    }
  }

  Future<bool> resetPassword() async {
    if (!canReset) return false;
    resetState.value = LoadState.loading;
    resetError.value = null;
    try {
      await _repository.resetPassword(email: email.value, code: _code, newPassword: password.value);
      clearSecrets();
      resetState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      resetError.value = error.message;
      resetState.value = LoadState.failed;
      return false;
    }
  }

  void _startCountdown() {
    _timer?.cancel();
    resendRemaining.value = resendWindowSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      resendRemaining.value--;
      if (resendRemaining.value <= 0) timer.cancel();
    });
  }

  @override
  void onClose() {
    ZlUserScope.unregister(_scopeName);
    _timer?.cancel();
    clearSecrets();
    super.onClose();
  }
}
