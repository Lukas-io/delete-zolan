import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_email_entry.dart';
import 'package:zolan/controller/common/zl_password_confirmation.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/zl_password_policy.dart';
import 'package:zolan/core/services/zl_resend_countdown.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

class ForgotResend {
  const ForgotResend.sent() : failureMessage = null;

  const ForgotResend.failed(String this.failureMessage);

  final String? failureMessage;

  bool get sent => failureMessage == null;
}

// TODO(design): N2 wrong or expired code and too many attempts show inline text only
class ForgotController extends GetxController with ZlEmailEntry, ZlPasswordConfirmation {
  ForgotController(this._repository);

  final SessionRepository _repository;
  late final ZlPasswordPolicy _policy = ZlPasswordPolicy(_repository);

  @override
  void onInit() {
    super.onInit();
    unawaited(_policy.load());
  }

  final RxnInt otpLength = RxnInt();
  final Rxn<ZlFieldFailure> otpError = Rxn<ZlFieldFailure>();
  final Rxn<ZlFieldFailure> resetError = Rxn<ZlFieldFailure>();
  final Rx<LoadState> requestState = LoadState.idle.obs;
  final Rx<LoadState> verifyState = LoadState.idle.obs;
  final Rx<LoadState> resetState = LoadState.idle.obs;
  final ZlResendCountdown resend = ZlResendCountdown();
  final RxBool isResending = false.obs;

  String _code = '';

  bool get canRequest => isEmailAccepted && requestState.value != LoadState.loading;

  bool get isPasswordLongEnough => _policy.isSatisfiedBy(password.value);

  bool get showsPasswordTooShort => confirmPassword.value.isNotEmpty && !isPasswordLongEnough;

  bool get showsMismatchError => isPasswordLongEnough && showsMismatch;

  bool get canReset =>
      isPasswordLongEnough &&
      confirmPassword.value.isNotEmpty &&
      passwordsMatch &&
      resetState.value != LoadState.loading;

  void clearSecrets() {
    _code = '';
    clearPasswords();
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
      final request = await _repository.requestPasswordReset(trimmedEmail);
      otpLength.value = request.length;
      requestState.value = LoadState.loaded;
      resend.start();
      return true;
    } on ZlApiException {
      emailServerError.value = const ZlFieldFailure(ZlFieldIssue.emailInvalid);
      requestState.value = LoadState.failed;
      return false;
    }
  }

  Future<bool> verifyCode(String code) async {
    if (verifyState.value == LoadState.loading) return false;
    verifyState.value = LoadState.loading;
    otpError.value = null;
    final isValid = await _repository.verifyOtp(destination: trimmedEmail, code: code);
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
    if (resend.isActive || isResending.value) return null;
    isResending.value = true;
    otpError.value = null;
    try {
      final request = await _repository.requestPasswordReset(trimmedEmail);
      otpLength.value = request.length;
      resend.start();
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
      await _repository.resetPassword(email: trimmedEmail, code: _code, newPassword: password.value);
      clearSecrets();
      resetState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      resetError.value = ZlFieldFailure.server(error.message);
      resetState.value = LoadState.failed;
      return false;
    }
  }

  @override
  void onClose() {
    clearSecrets();
    super.onClose();
  }
}
