import 'package:get/get.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:zolan/core/services/zl_resend_countdown.dart';
import 'package:zolan/core/validation/zl_email.dart';
import 'package:zolan/core/validation/zl_password.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

class ForgotResend {
  const ForgotResend.sent() : failureMessage = null;

  const ForgotResend.failed(String this.failureMessage);

  final String? failureMessage;

  bool get sent => failureMessage == null;
}

class ForgotController extends GetxController {
  ForgotController(this._repository);

  static const int codeLength = 6;
  static const String _scopeName = 'forgot';

  final SessionRepository _repository;

  final RxString email = ''.obs;
  final RxString password = ''.obs;
  final RxString confirmPassword = ''.obs;
  final Rxn<ZlFieldFailure> emailError = Rxn<ZlFieldFailure>();
  final Rxn<ZlFieldFailure> otpError = Rxn<ZlFieldFailure>();
  final RxBool isEmailTouched = false.obs;
  final Rxn<ZlFieldFailure> resetError = Rxn<ZlFieldFailure>();
  final Rx<LoadState> requestState = LoadState.idle.obs;
  final Rx<LoadState> verifyState = LoadState.idle.obs;
  final Rx<LoadState> resetState = LoadState.idle.obs;
  final ZlResendCountdown resend = ZlResendCountdown();
  final RxBool isResending = false.obs;

  String _code = '';

  bool get isEmailValid => ZlEmail.isValid(email.value);

  ZlFieldFailure? get shownEmailError {
    if (emailError.value != null) return emailError.value;
    if (isEmailTouched.value && email.value.isNotEmpty && !isEmailValid) {
      return const ZlFieldFailure(ZlFieldIssue.emailInvalid);
    }
    return null;
  }

  bool get canRequest => isEmailValid && emailError.value == null && requestState.value != LoadState.loading;

  bool get isPasswordLongEnough => ZlPassword.meetsMinimum(password.value);

  bool get passwordsMatch => password.value == confirmPassword.value;

  bool get showsPasswordTooShort => confirmPassword.value.isNotEmpty && !isPasswordLongEnough;

  bool get showsMismatch =>
      isPasswordLongEnough && confirmPassword.value.length >= password.value.length && !passwordsMatch;

  bool get canReset =>
      isPasswordLongEnough &&
      confirmPassword.value.isNotEmpty &&
      passwordsMatch &&
      resetState.value != LoadState.loading;

  bool get isCountingDown => resend.isActive;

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
    resend.clear();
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
      emailError.value = const ZlFieldFailure(ZlFieldIssue.emailInvalid);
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
    otpError.value = const ZlFieldFailure(ZlFieldIssue.otpIncorrect);
    verifyState.value = LoadState.failed;
    return false;
  }

  Future<ForgotResend?> resendCode() async {
    if (isCountingDown || isResending.value) return null;
    isResending.value = true;
    otpError.value = null;
    try {
      await _repository.requestPasswordReset(email.value);
      _startCountdown();
      return const ForgotResend.sent();
    } on ZlApiException catch (error) {
      return ForgotResend.failed(error.message);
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
      resetError.value = ZlFieldFailure.server(error.message);
      resetState.value = LoadState.failed;
      return false;
    }
  }

  void _startCountdown() => resend.start();

  @override
  void onClose() {
    ZlUserScope.unregister(_scopeName);
    clearSecrets();
    super.onClose();
  }
}
