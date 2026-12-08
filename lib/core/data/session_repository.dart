import 'package:zolan/core/copy/session_copy.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_copy.dart';
import 'package:zolan/core/data/mock_identity.dart';
import 'package:zolan/core/data/mock_business_catalog.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/data/zl_wire.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/auth/business_signup.dart';
import 'package:zolan/model/auth/login_result.dart';
import 'package:zolan/model/account/delete_reason.dart';
import 'package:zolan/model/auth/otp_request.dart';
import 'package:zolan/model/auth/password_policy.dart';
import 'package:zolan/model/auth/pin_policy.dart';
import 'package:zolan/model/auth/signup_draft.dart';
import 'package:zolan/model/business/business_profile.dart';
import 'package:zolan/core/data/mock_kyc.dart';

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

class MockSessionRepository implements SessionRepository {
  MockSessionRepository(this._store, this._ledger, {ZlTokenStore? tokens}) : _tokens = tokens ?? ZlSecureStore.instance;

  final MockAccountStore _store;
  final MockLedger _ledger;
  final ZlTokenStore _tokens;

  @override
  Future<PasswordPolicy> getPasswordPolicy({AccountType accountType = AccountType.individual}) async {
    // TODO(api): GAPS S21 password rules are not served by the backend
    await MockLatency.wait();
    return _policyFor(accountType);
  }

  @override
  Future<PinPolicy> getPinPolicy() async {
    // TODO(api): GAPS S73 PIN length and rules and the OTP length are not served by the backend
    await MockLatency.wait();
    return MockIdentity.pinPolicy;
  }

  @override
  Future<BusinessSignupOptions> getBusinessSignupOptions() async {
    // TODO(api): GAPS BZ30 no endpoint serves the Business sign up option lists
    await MockLatency.wait(MockCall.list);
    return MockBusinessCatalog.signupOptions;
  }

  @override
  Future<List<DeleteReason>> getDeleteReasons() async {
    // TODO(api): GAPS S4 delete account reasons are not served by the backend
    await MockLatency.wait();
    return MockIdentity.deleteReasons;
  }

  PasswordPolicy _policyFor(AccountType accountType) =>
      accountType == AccountType.business ? MockIdentity.businessPasswordPolicy : MockIdentity.individualPasswordPolicy;

  void _requireStrong(String password, {AccountType accountType = AccountType.individual}) {
    if (!_policyFor(accountType).isSatisfiedBy(password)) throw const ZlApiException(MockCopy.weakPassword);
  }

  @override
  bool get hasSession => _store.hasSession;

  @override
  Future<bool> isOnboarded() async {
    await MockLatency.wait();
    return _store.onboarded || _tokens.hasSession;
  }

  @override
  Future<void> markOnboarded() async {
    await MockLatency.wait(MockCall.action);
    _store.onboarded = true;
  }

  @override
  Future<LoginResult> login({required String email, required String password}) async {
    await MockLatency.wait(MockCall.action);
    if (email.trim().isEmpty || password.isEmpty) {
      throw const ZlApiException(MockCopy.loginFieldsRequired);
    }
    if (password == MockIdentity.wrongPassword) {
      throw const ZlApiException(MockCopy.loginIncorrect, statusCode: 401);
    }
    // TODO(design): N1 emailed sign in code screen, the mock persona has the sign in code switched off
    _switchPersona(email);
    if (_store.user.isAuthenticatorEnabled) {
      // TODO(api): GAPS S81 the login challenge for authenticator two-factor has no endpoint
      return const LoginResult.challenge(
        challengeId: MockIdentity.authenticatorChallengeId,
        method: LoginChallengeMethod.authenticator,
      );
    }
    if (_store.user.emailTwoFactorEnabled) return const LoginResult.challenge(challengeId: MockIdentity.challengeId);
    await _openSession();
    return LoginResult.signedIn(_store.user);
  }

  @override
  Future<UserProfile> verifyLoginCode({
    required String email,
    required String challengeId,
    required String code,
  }) async {
    await MockLatency.wait(MockCall.action);
    if (challengeId == MockIdentity.authenticatorChallengeId) {
      final isValid = RegExp(r'^\d{6}$').hasMatch(code) && !MockSwitches.twoFactorInvalidCode.value;
      if (!isValid) throw const ZlApiException(MockCopy.twoFactorCodeIncorrect, statusCode: 400);
    } else if (challengeId != MockIdentity.challengeId || !_isAcceptedCode(code)) {
      throw const ZlApiException(MockCopy.loginCodeInvalid, statusCode: 400);
    }
    await _openSession();
    return _store.user;
  }

  @override
  Future<void> signUp(
    SignupDraft draft, {
    AccountType accountType = AccountType.individual,
    BusinessSignupDetails? business,
  }) async {
    await MockLatency.wait(MockCall.action);
    _requireStrong(draft.password, accountType: accountType);
    if (accountType == AccountType.business) _requireBusinessDetails(business);
    if (draft.email.trim().toLowerCase() == MockIdentity.existingEmail) {
      throw const ZlApiException(MockCopy.emailExists, code: ZlErrorCode.emailAlreadyExists, statusCode: 409);
    }
    final email = draft.email.trim();
    final handle = email.split('@').first.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '_');
    final digits = draft.phone.replaceAll(RegExp(r'\D'), '').replaceFirst(RegExp(r'^0+'), '');
    _store.user = ZlWire.user({
      'id': 'usr_${DateTime.now().millisecondsSinceEpoch}',
      'email': email,
      'firstName': draft.firstName.isEmpty ? 'Zolan' : draft.firstName,
      'lastName': draft.lastName,
      'username': handle,
      'emailAlias': '$handle@zolan.app',
      'phoneNumber': '${draft.countryDialCode}$digits',
      'country': draft.country,
      'hasOnboarded': true,
      'emailTwoFactorEnabled': false,
      'kycTier': KycTier.none.wire,
      'accountType': accountType.wire,
      'kycStatus': KycStatus.notSubmitted.wire,
      'kycFlags': MockKyc.flagsFor(KycTier.none, accountType).toJson(),
      'createdAt': DateTime.now().toIso8601String(),
    });
    if (business != null) _openBusiness(draft, business);
    _store.password = draft.password;
    await _openSession();
  }

  @override
  Future<OtpRequest> requestOtp(String destination) async {
    await MockLatency.wait(MockCall.action);
    if (destination.trim().isEmpty) {
      throw const ZlApiException(MockCopy.otpDestinationInvalid);
    }
    return const OtpRequest(length: MockIdentity.otpLength);
  }

  @override
  Future<bool> verifyOtp({required String destination, required String code}) async {
    await MockLatency.wait(MockCall.action);
    return _isAcceptedCode(code);
  }

  @override
  Future<void> setPin(String pin) async {
    await MockLatency.wait(MockCall.action);
    _requireValidPin(pin);
    if (MockIdentity.pinPolicy.isRejected(pin)) throw const ZlApiException(MockCopy.pinWeak);
    _store.pin = pin;
  }

  @override
  Future<bool> verifyPin(String pin) async {
    await MockLatency.wait(MockCall.action);
    return _checkPin(pin);
  }

  @override
  Future<void> logout() async {
    await MockLatency.wait(MockCall.action);
    _store.hasSession = false;
  }

  @override
  Future<void> logoutEverywhere() async {
    await MockLatency.wait(MockCall.action);
    _store.hasSession = false;
  }

  @override
  void discardLocalSession() {
    _store.hasSession = false;
    _store.failedPinAttempts = 0;
  }

  @override
  Future<OtpRequest> requestPasswordReset(String email) async {
    await MockLatency.wait(MockCall.action);
    if (email.trim().isEmpty || !email.contains('@')) {
      throw const ZlApiException(MockCopy.emailInvalid);
    }
    return const OtpRequest(length: MockIdentity.otpLength);
  }

  @override
  Future<void> resetPassword({required String email, required String code, required String newPassword}) async {
    await MockLatency.wait(MockCall.action);
    if (MockIdentity.rejectedCodes.contains(code)) {
      throw const ZlApiException(MockCopy.resetCodeInvalid);
    }
    _requireStrong(newPassword);
    _store.password = newPassword;
  }

  @override
  Future<void> changePassword({required String current, required String next}) async {
    await MockLatency.wait(MockCall.action);
    if (current == MockIdentity.wrongPassword) {
      throw const ZlApiException(MockCopy.currentPasswordIncorrect);
    }
    _requireStrong(next);
    _store.password = next;
  }

  @override
  Future<void> changePin({required String current, required String next}) async {
    await MockLatency.wait(MockCall.action);
    if (current != _store.pin) {
      throw const ZlApiException(MockCopy.currentPinIncorrect, code: ZlErrorCode.pinIncorrect);
    }
    _requireValidPin(next);
    _store.pin = next;
  }

  @override
  Future<void> deleteAccount({required String pin}) async {
    await MockLatency.wait(MockCall.action);
    if (!_checkPin(pin)) {
      throw const ZlApiException(SessionCopy.pinIncorrect, code: ZlErrorCode.pinIncorrect);
    }
    _store.hasSession = false;
  }

  @override
  Future<UserProfile?> restoreSession() async {
    await MockLatency.wait();
    return _store.hasSession || _tokens.hasSession ? _store.user : null;
  }

  void _switchPersona(String email) {
    if (email.trim().toLowerCase() == _store.user.email.toLowerCase()) return;
    final wantsBusiness = MockAccountStore.isBusinessPersona(email);
    if (wantsBusiness == _store.user.isBusiness) return;
    if (wantsBusiness) {
      _store.useBusinessPersona();
      _ledger.seedBusiness();
    } else {
      _store.usePersonalPersona();
      _ledger.seedPersonal();
    }
  }

  void _requireBusinessDetails(BusinessSignupDetails? business) {
    final options = MockBusinessCatalog.signupOptions;
    final isComplete =
        business != null &&
        business.businessName.trim().isNotEmpty &&
        options.interests.any((option) => option.id == business.primaryInterestId) &&
        options.referralSources.any((option) => option.id == business.referralSourceId);
    if (!isComplete) throw const ZlApiException(SessionCopy.businessDetailsIncomplete);
  }

  void _openBusiness(SignupDraft draft, BusinessSignupDetails business) {
    _store.business.reset(
      BusinessProfile(
        businessName: business.businessName.trim(),
        email: draft.email.trim(),
        phoneDialCode: draft.countryDialCode,
        phone: draft.phone,
        primaryInterestId: business.primaryInterestId,
        referralSourceId: business.referralSourceId,
      ),
    );
    _ledger.seedBusiness();
  }

  void _requireValidPin(String pin) {
    if (!MockIdentity.pinPolicy.isValid(pin)) {
      throw ZlApiException(MockCopy.pinLength(MockIdentity.pinPolicy.length));
    }
  }

  bool _isAcceptedCode(String code) {
    final isDigits = RegExp(r'^\d+$').hasMatch(code);
    if (!isDigits || !MockIdentity.codeLengths.contains(code.length)) return false;
    return !MockIdentity.rejectedCodes.contains(code);
  }

  Future<void> _openSession() async {
    _store.hasSession = true;
    if (!MockSwitches.persistSession.value) return;
    await _tokens.save(accessToken: MockIdentity.accessToken, refreshToken: MockIdentity.refreshToken);
  }

  bool _checkPin(String pin) {
    final limit = MockSwitches.pinLockAfter.value;
    if (_store.failedPinAttempts >= limit) throw _pinLocked();
    if (pin == _store.pin) {
      _store.failedPinAttempts = 0;
      return true;
    }
    _store.failedPinAttempts++;
    if (_store.failedPinAttempts >= limit) throw _pinLocked();
    return false;
  }

  ZlApiException _pinLocked() {
    MockLatency.onSessionEnd?.call(ZlErrorCode.pinLocked);
    return const ZlApiException(SessionCopy.pinLocked, code: ZlErrorCode.pinLocked);
  }
}
