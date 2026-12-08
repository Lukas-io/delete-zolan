import 'package:zolan/l10n/zl_strings.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

String? signupFieldText(ZlStrings strings, ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.emailInvalid => strings.authSignupEmailInvalid,
    ZlFieldIssue.emailTaken => strings.authSignupEmailTaken,
    ZlFieldIssue.phoneInvalid => strings.authSignupPhoneInvalid,
    ZlFieldIssue.passwordMismatch => strings.authSignupPasswordMismatch,
    ZlFieldIssue.otpInvalid => strings.authSignupInvalidCode,
    ZlFieldIssue.pinMismatch => strings.authSignupPinMismatch,
    ZlFieldIssue.server => failure.detail,
    _ => strings.commonSomethingWentWrong,
  };
}

String? forgotFieldText(ZlStrings strings, ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.emailInvalid => strings.authForgotEmailInvalid,
    ZlFieldIssue.otpIncorrect => strings.authForgotOtpIncorrect,
    ZlFieldIssue.passwordTooShort => strings.authForgotPasswordTooShort,
    ZlFieldIssue.passwordMismatch => strings.authForgotPasswordMismatch,
    ZlFieldIssue.server => failure.detail,
    _ => strings.commonSomethingWentWrong,
  };
}

String? loginFieldText(ZlStrings strings, ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.pinIncorrect => strings.authLoginPinIncorrect,
    ZlFieldIssue.server => failure.detail,
    _ => strings.commonSomethingWentWrong,
  };
}

String? moneyFieldText(ZlStrings strings, ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.server => failure.detail,
    _ => strings.commonSomethingWentWrong,
  };
}

String? accountFieldText(ZlStrings strings, ZlFieldFailure? failure) {
  if (failure == null) return null;
  return switch (failure.issue) {
    ZlFieldIssue.passwordTooShort => strings.accountPasswordTooShort,
    ZlFieldIssue.passwordMismatch => strings.accountPasswordMismatch,
    ZlFieldIssue.pinIncorrect => strings.accountPinIncorrect,
    ZlFieldIssue.pinMismatch => strings.accountPinMismatch,
    ZlFieldIssue.server => failure.detail,
    _ => strings.commonSomethingWentWrong,
  };
}
