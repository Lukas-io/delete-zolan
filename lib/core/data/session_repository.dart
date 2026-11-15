import 'package:zolan/core/copy/session_copy.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/auth/signup_draft.dart';

abstract interface class SessionRepository {
  bool get hasSession;

  Future<bool> isOnboarded();

  Future<void> markOnboarded();

  Future<UserProfile> login({
    required String identifier,
    required String password,
  });

  Future<void> signUp(SignupDraft draft);

  Future<void> requestOtp(String destination);

  Future<bool> verifyOtp({required String destination, required String code});

  Future<void> setPin(String pin);

  Future<bool> verifyPin(String pin);

  Future<void> logout();

  Future<void> logoutEverywhere();

  void discardLocalSession();

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<void> changePassword({required String current, required String next});

  Future<void> changePin({required String current, required String next});

  Future<void> deleteAccount({required String pin});

  Future<UserProfile?> restoreSession();
}

class MockSessionRepository implements SessionRepository {
  MockSessionRepository(this._store, {ZlTokenStore? tokens}) : _tokens = tokens ?? ZlSecureStore.instance;

  static const String _mockAccessToken = 'mock-access-token';
  static const String _mockRefreshToken = 'mock-refresh-token';

  final MockAccountStore _store;
  final ZlTokenStore _tokens;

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
  Future<UserProfile> login({
    required String identifier,
    required String password,
  }) async {
    await MockLatency.wait(MockCall.action);
    if (identifier.trim().isEmpty || password.isEmpty) {
      throw const ZlApiException(
        'Enter your email or phone number and password.',
      );
    }
    if (password == 'wrong') {
      throw const ZlApiException(
        'Incorrect email or password. Please try again.',
      );
    }
    await _openSession();
    return _store.user;
  }

  @override
  Future<void> signUp(SignupDraft draft) async {
    await MockLatency.wait(MockCall.action);
    if (draft.email.trim().toLowerCase() == 'exists@zolan.app') {
      throw const ZlApiException('An account with this email already exists.');
    }
    final firstName = draft.firstName.isEmpty ? 'Zolan' : draft.firstName;
    _store.user = UserProfile(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      firstName: firstName,
      lastName: draft.lastName,
      email: draft.email.trim(),
      phone: draft.phone
          .replaceAll(RegExp(r'\D'), '')
          .replaceFirst(RegExp(r'^0+'), ''),
      countryDialCode: draft.countryDialCode,
      country: draft.country,
      kycStatus: KycStatus.unverified,
      createdAt: DateTime.now(),
    );
    _store.password = draft.password;
    await _openSession();
  }

  @override
  Future<void> requestOtp(String destination) async {
    await MockLatency.wait(MockCall.action);
    if (destination.trim().isEmpty) {
      throw const ZlApiException(
        'We could not send a code to this destination.',
      );
    }
  }

  @override
  Future<bool> verifyOtp({
    required String destination,
    required String code,
  }) async {
    await MockLatency.wait(MockCall.action);
    final isDigits = RegExp(r'^\d+$').hasMatch(code);
    final rightLength = code.length == 4 || code.length == 6;
    if (!isDigits || !rightLength) return false;
    return code != '0000' && code != '000000';
  }

  @override
  Future<void> setPin(String pin) async {
    await MockLatency.wait(MockCall.action);
    if (!_isValidPin(pin)) {
      throw const ZlApiException('Your PIN must be 6 digits.');
    }
    if (_isRejectedPin(pin)) {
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
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    await MockLatency.wait(MockCall.action);
    if (code == '000000' || code == '0000') {
      throw const ZlApiException('That code is invalid or has expired.');
    }
    if (newPassword.length < 8) {
      throw const ZlApiException('Password must be at least 8 characters.');
    }
    _store.password = newPassword;
  }

  @override
  Future<void> changePassword({
    required String current,
    required String next,
  }) async {
    await MockLatency.wait(MockCall.action);
    if (current == 'wrong') {
      throw const ZlApiException('Your current password is incorrect.');
    }
    if (next.length < 8) {
      throw const ZlApiException('Password must be at least 8 characters.');
    }
    _store.password = next;
  }

  @override
  Future<void> changePin({
    required String current,
    required String next,
  }) async {
    await MockLatency.wait(MockCall.action);
    if (current != _store.pin) {
      throw const ZlApiException('Your current PIN is incorrect.', code: ZlErrorCode.pinIncorrect);
    }
    if (!_isValidPin(next)) {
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

  bool _isValidPin(String pin) => RegExp(r'^(\d{4}|\d{6})$').hasMatch(pin);

  bool _isRejectedPin(String pin) => RegExp(r'^0+$').hasMatch(pin);
}
