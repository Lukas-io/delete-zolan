import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/copy/session_copy.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_business_catalog.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/data/zl_wire.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/validation/zl_pin.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/auth/business_signup.dart';
import 'package:zolan/model/auth/login_result.dart';
import 'package:zolan/model/account/delete_reason.dart';
import 'package:zolan/model/auth/password_policy.dart';
import 'package:zolan/model/auth/signup_draft.dart';
import 'package:zolan/model/business/business_profile.dart';

abstract interface class SessionRepository {
  Future<List<DeleteReason>> getDeleteReasons();

  Future<PasswordPolicy> getPasswordPolicy({AccountType accountType = AccountType.individual});

  Future<BusinessSignupOptions> getBusinessSignupOptions();

  bool get hasSession;

  Future<bool> isOnboarded();

  Future<void> markOnboarded();

  Future<LoginResult> login({required String email, required String password});

  Future<UserProfile> verifyLoginCode({required String email, required String challengeId, required String code});

  Future<void> signUp(SignupDraft draft, {AccountType accountType = AccountType.individual, BusinessSignupDetails? business});

  Future<void> requestOtp(String destination);

  Future<bool> verifyOtp({required String destination, required String code});

  Future<void> setPin(String pin);

  Future<bool> verifyPin(String pin);

  Future<void> logout();

  Future<void> logoutEverywhere();

  void discardLocalSession();

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({required String email, required String code, required String newPassword});

  Future<void> changePassword({required String current, required String next});

  Future<void> changePin({required String current, required String next});

  Future<void> deleteAccount({required String pin});

  Future<UserProfile?> restoreSession();
}

class MockSessionRepository implements SessionRepository {
  MockSessionRepository(this._store, this._ledger, {ZlTokenStore? tokens}) : _tokens = tokens ?? ZlSecureStore.instance;

  static const String _mockAccessToken = 'mock-access-token';
  static const String _mockRefreshToken = 'mock-refresh-token';
  static const String _mockChallengeId = 'mock-challenge';

  static const PasswordPolicy _individualPolicy = PasswordPolicy(
    minLength: 8,
    rules: [
      PasswordRule.minLength,
      PasswordRule.uppercase,
      PasswordRule.lowercase,
      PasswordRule.number,
      PasswordRule.symbol,
    ],
  );
  static const PasswordPolicy _businessPolicy = PasswordPolicy(
    minLength: 8,
    rules: [PasswordRule.minLength, PasswordRule.number, PasswordRule.letter, PasswordRule.symbol],
  );
  static const String _weakPasswordMessage = 'Password does not meet the requirements.';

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
  Future<BusinessSignupOptions> getBusinessSignupOptions() async {
    // TODO(api): GAPS BZ30 no endpoint serves the Business sign up option lists
    await MockLatency.wait(MockCall.list);
    return MockBusinessCatalog.signupOptions;
  }

  @override
  Future<List<DeleteReason>> getDeleteReasons() async {
    // TODO(api): GAPS S4 delete account reasons are not served by the backend
    await MockLatency.wait();
    return const [
      DeleteReason(id: 'no_longer_needed', label: AccountCopy.reasonNoLongerNeeded),
      DeleteReason(id: 'switching', label: AccountCopy.reasonSwitching),
      DeleteReason(id: 'mistake', label: AccountCopy.reasonMistake),
      DeleteReason(id: 'not_satisfied', label: AccountCopy.reasonNotSatisfied),
      DeleteReason(id: 'trouble', label: AccountCopy.reasonTrouble),
      DeleteReason(id: 'others', label: AccountCopy.reasonOthers, isOthers: true),
    ];
  }

  PasswordPolicy _policyFor(AccountType accountType) =>
      accountType == AccountType.business ? _businessPolicy : _individualPolicy;

  void _requireStrong(String password, {AccountType accountType = AccountType.individual}) {
    if (!_policyFor(accountType).isSatisfiedBy(password)) throw const ZlApiException(_weakPasswordMessage);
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
      throw const ZlApiException('Enter your email or phone number and password.');
    }
    if (password == 'wrong') {
      throw const ZlApiException('Incorrect email or password. Please try again.', statusCode: 401);
    }
    // TODO(design): N1 emailed sign in code screen, the mock persona has the sign in code switched off
    _switchPersona(email);
    if (_store.user.emailTwoFactorEnabled) return const LoginResult.challenge(challengeId: _mockChallengeId);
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
    if (challengeId != _mockChallengeId || !_isAcceptedCode(code)) {
      throw const ZlApiException('Invalid code. Please try again.', statusCode: 400);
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
    if (draft.email.trim().toLowerCase() == 'exists@zolan.app') {
      throw const ZlApiException(
        'An account with this email already exists.',
        code: ZlErrorCode.emailAlreadyExists,
        statusCode: 409,
      );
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
      'createdAt': DateTime.now().toIso8601String(),
    });
    if (business != null) _openBusiness(draft, business);
    _store.password = draft.password;
    await _openSession();
  }

  @override
  Future<void> requestOtp(String destination) async {
    await MockLatency.wait(MockCall.action);
    if (destination.trim().isEmpty) {
      throw const ZlApiException('We could not send a code to this destination.');
    }
  }

  @override
  Future<bool> verifyOtp({required String destination, required String code}) async {
    await MockLatency.wait(MockCall.action);
    return _isAcceptedCode(code);
  }

  @override
  Future<void> setPin(String pin) async {
    await MockLatency.wait(MockCall.action);
    if (!ZlPin.isValid(pin)) {
      throw const ZlApiException('Your PIN must be 6 digits.');
    }
    if (ZlPin.isRejected(pin)) {
      throw const ZlApiException('Choose a PIN that is harder to guess.');
    }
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
  Future<void> requestPasswordReset(String email) async {
    await MockLatency.wait(MockCall.action);
    if (email.trim().isEmpty || !email.contains('@')) {
      throw const ZlApiException('Enter a valid email address.');
    }
  }

  @override
  Future<void> resetPassword({required String email, required String code, required String newPassword}) async {
    await MockLatency.wait(MockCall.action);
    if (code == '000000' || code == '0000') {
      throw const ZlApiException('That code is invalid or has expired.');
    }
    _requireStrong(newPassword);
    _store.password = newPassword;
  }

  @override
  Future<void> changePassword({required String current, required String next}) async {
    await MockLatency.wait(MockCall.action);
    if (current == 'wrong') {
      throw const ZlApiException('Your current password is incorrect.');
    }
    _requireStrong(next);
    _store.password = next;
  }

  @override
  Future<void> changePin({required String current, required String next}) async {
    await MockLatency.wait(MockCall.action);
    if (current != _store.pin) {
      throw const ZlApiException('Your current PIN is incorrect.', code: ZlErrorCode.pinIncorrect);
    }
    if (!ZlPin.isValid(next)) {
      throw const ZlApiException('Your PIN must be 6 digits.');
    }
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

  bool _isAcceptedCode(String code) {
    final isDigits = RegExp(r'^\d+$').hasMatch(code);
    final rightLength = code.length == 4 || code.length == 6;
    if (!isDigits || !rightLength) return false;
    return code != '0000' && code != '000000';
  }

  Future<void> _openSession() async {
    _store.hasSession = true;
    if (!MockSwitches.persistSession.value) return;
    await _tokens.save(accessToken: _mockAccessToken, refreshToken: _mockRefreshToken);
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
