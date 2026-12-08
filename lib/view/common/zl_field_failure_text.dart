import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/copy/auth_forgot_copy.dart';
import 'package:zolan/core/copy/auth_login_copy.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

String? signupFieldText(ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.emailInvalid => AuthSignupCopy.emailInvalid,
    ZlFieldIssue.emailTaken => AuthSignupCopy.emailTaken,
    ZlFieldIssue.phoneInvalid => AuthSignupCopy.phoneInvalid,
    ZlFieldIssue.passwordMismatch => AuthSignupCopy.passwordMismatch,
    ZlFieldIssue.otpInvalid => AuthSignupCopy.invalidCode,
    ZlFieldIssue.pinMismatch => AuthSignupCopy.pinMismatch,
    ZlFieldIssue.server => failure.detail,
    _ => Copy.somethingWentWrong,
  };
}

String? forgotFieldText(ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.emailInvalid => AuthForgotCopy.emailInvalid,
    ZlFieldIssue.otpIncorrect => AuthForgotCopy.otpIncorrect,
    ZlFieldIssue.passwordTooShort => AuthForgotCopy.passwordTooShort,
    ZlFieldIssue.passwordMismatch => AuthForgotCopy.passwordMismatch,
    ZlFieldIssue.server => failure.detail,
    _ => Copy.somethingWentWrong,
  };
}

String? loginFieldText(ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.pinIncorrect => AuthLoginCopy.pinIncorrect,
    ZlFieldIssue.server => failure.detail,
    _ => Copy.somethingWentWrong,
  };
}

String? moneyFieldText(ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.server => failure.detail,
    _ => Copy.somethingWentWrong,
  };
}

String? accountFieldText(ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.passwordTooShort => AccountCopy.passwordTooShort,
    ZlFieldIssue.passwordMismatch => AccountCopy.passwordMismatch,
    ZlFieldIssue.pinIncorrect => AccountCopy.pinIncorrect,
    ZlFieldIssue.pinMismatch => AccountCopy.pinMismatch,
    ZlFieldIssue.server => failure.detail,
    _ => Copy.somethingWentWrong,
  };
}
