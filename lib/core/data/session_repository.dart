import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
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

  Future<void> requestPasswordReset(String email);

  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  Future<void> changePassword({required String current, required String next});

  Future<void> changePin({required String current, required String next});

  Future<void> deleteAccount();

  Future<UserProfile?> restoreSession();
}

class MockSessionRepository implements SessionRepository {
  MockSessionRepository(this._store);

  final MockAccountStore _store;

  @override
  bool get hasSession => _store.hasSession;

  @override
  Future<bool> isOnboarded() async {
    await MockLatency.wait();
    return _store.onboarded;
  }

  @override
  Future<void> markOnboarded() async {
    await MockLatency.wait();
    _store.onboarded = true;
  }

  @override
  Future<UserProfile> login({
    required String identifier,
    required String password,
  }) async {
    await MockLatency.wait();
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
    _store.hasSession = true;
    return _store.user;
  }

  @override
  Future<void> signUp(SignupDraft draft) async {
    await MockLatency.wait();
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
    _store.hasSession = true;
  }

  @override
  Future<void> requestOtp(String destination) async {
    await MockLatency.wait();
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
    await MockLatency.wait();
    final isDigits = RegExp(r'^\d+$').hasMatch(code);
    final rightLength = code.length == 4 || code.length == 6;
    if (!isDigits || !rightLength) return false;
    return code != '0000' && code != '000000';
  }

  @override
  Future<void> setPin(String pin) async {
    await MockLatency.wait();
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
    await MockLatency.wait();
    return _isValidPin(pin) && !_isRejectedPin(pin);
  }

  @override
  Future<void> logout() async {
    await MockLatency.wait();
    _store.hasSession = false;
  }

  @override
  Future<void> requestPasswordReset(String email) async {
    await MockLatency.wait();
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
    await MockLatency.wait();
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
    await MockLatency.wait();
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
    await MockLatency.wait();
    if (_isRejectedPin(current)) {
      throw const ZlApiException('Your current PIN is incorrect.');
    }
    if (!_isValidPin(next)) {
      throw const ZlApiException('Your PIN must be 6 digits.');
    }
    _store.pin = next;
  }

  @override
  Future<void> deleteAccount() async {
    await MockLatency.wait();
    _store.hasSession = false;
  }

  @override
  Future<UserProfile?> restoreSession() async {
    await MockLatency.wait();
    return _store.hasSession ? _store.user : null;
  }

  bool _isValidPin(String pin) => RegExp(r'^(\d{4}|\d{6})$').hasMatch(pin);

  bool _isRejectedPin(String pin) => RegExp(r'^0+$').hasMatch(pin);
}
