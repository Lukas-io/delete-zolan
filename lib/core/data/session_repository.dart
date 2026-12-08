import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/auth/business_signup.dart';
import 'package:zolan/model/auth/login_result.dart';
import 'package:zolan/model/account/delete_reason.dart';
import 'package:zolan/model/auth/otp_request.dart';
import 'package:zolan/model/auth/password_policy.dart';
import 'package:zolan/model/auth/pin_policy.dart';
import 'package:zolan/model/auth/signup_draft.dart';

abstract interface class SessionRepository {
  Future<List<DeleteReason>> getDeleteReasons();

  Future<PasswordPolicy> getPasswordPolicy({AccountType accountType = AccountType.individual});

  Future<PinPolicy> getPinPolicy();

  Future<BusinessSignupOptions> getBusinessSignupOptions();

  bool get hasSession;

  Future<bool> isOnboarded();

  Future<void> markOnboarded();

  Future<LoginResult> login({required String email, required String password});

  Future<UserProfile> verifyLoginCode({required String email, required String challengeId, required String code});

  Future<void> signUp(
    SignupDraft draft, {
    AccountType accountType = AccountType.individual,
    BusinessSignupDetails? business,
  });

  Future<OtpRequest> requestOtp(String destination);

  Future<bool> verifyOtp({required String destination, required String code});

  Future<void> setPin(String pin);

  Future<bool> verifyPin(String pin);

  Future<void> logout();

  Future<void> logoutEverywhere();

  void discardLocalSession();

  Future<OtpRequest> requestPasswordReset(String email);

  Future<void> resetPassword({required String email, required String code, required String newPassword});

  Future<void> changePassword({required String current, required String next});

  Future<void> changePin({required String current, required String next});

  Future<void> deleteAccount({required String pin});

  Future<UserProfile?> restoreSession();
}
