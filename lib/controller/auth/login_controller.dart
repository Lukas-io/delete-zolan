import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/auth_login_copy.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/copy/lock_copy.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/model/auth/login_credentials.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

class LoginController extends GetxController {
  LoginController(this._repository, this._session);

  final SessionRepository _repository;
  final SessionController _session;
  late final ZlBiometrics _biometrics = Get.find<ZlBiometrics>();

  final RxString identifier = ''.obs;
  final RxString password = ''.obs;
  final Rx<LoadState> loginState = LoadState.idle.obs;
  final Rxn<ZlFieldFailure> loginError = Rxn<ZlFieldFailure>();

  final Rx<LoadState> pinState = LoadState.idle.obs;
  final Rxn<ZlFieldFailure> pinError = Rxn<ZlFieldFailure>();
  final RxInt pinErrorCount = 0.obs;
  final RxBool isLoggingOut = false.obs;
  final RxBool canUseBiometrics = false.obs;
  final RxBool isCheckingBiometrics = false.obs;

  LoginCredentials get credentials => LoginCredentials(identifier: identifier.value, password: password.value);

  bool get isLoggingIn => loginState.value == LoadState.loading;

  bool get canSubmit => credentials.isValid && !isLoggingIn;

  bool get isVerifyingPin => pinState.value == LoadState.loading;

  String get biometricLabel => LockCopy.unlockWith(_biometrics.kind.value.label);

  String get firstName {
    final name = _session.user.value?.firstName.trim() ?? '';
    return name.isEmpty ? AuthLoginCopy.fallbackName : name;
  }

  void reset() {
    identifier.value = '';
    password.value = '';
    loginState.value = LoadState.idle;
    loginError.value = null;
    pinState.value = LoadState.idle;
    pinError.value = null;
    pinErrorCount.value = 0;
    isLoggingOut.value = false;
    canUseBiometrics.value = false;
    isCheckingBiometrics.value = false;
  }

  void setIdentifier(String value) {
    identifier.value = value;
    loginError.value = null;
  }

  void setPassword(String value) {
    password.value = value;
    loginError.value = null;
  }

  Future<bool> submit() async {
    if (!canSubmit) return false;
    loginState.value = LoadState.loading;
    loginError.value = null;
    try {
      // TODO(api): login takes an email only, the screen also accepts a phone number
      final result = await _repository.login(email: identifier.value.trim(), password: password.value);
      final profile = result.user;
      if (profile == null) {
        // TODO(design): N1 emailed sign in code screen
        loginError.value = const ZlFieldFailure(ZlFieldIssue.somethingWentWrong);
        loginState.value = LoadState.failed;
        return false;
      }
      _session.signedIn(profile);
      password.value = '';
      loginState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      loginError.value = ZlFieldFailure.server(error.message);
    } catch (_) {
      loginError.value = const ZlFieldFailure(ZlFieldIssue.somethingWentWrong);
    }
    loginState.value = LoadState.failed;
    return false;
  }

  void clearPinError() => pinError.value = null;

  Future<void> prepareBiometrics() async {
    canUseBiometrics.value = await _biometrics.isUsable();
  }

  Future<bool> unlockWithBiometrics() async {
    if (!canUseBiometrics.value || isCheckingBiometrics.value || isVerifyingPin) return false;
    isCheckingBiometrics.value = true;
    try {
      final isMatch = await _biometrics.authenticate(LockCopy.unlockReason);
      if (isMatch) _session.unlock();
      return isMatch && !_session.isLocked;
    } finally {
      isCheckingBiometrics.value = false;
    }
  }

  Future<bool> verifyPin(String pin) async {
    if (isVerifyingPin) return false;
    pinState.value = LoadState.loading;
    pinError.value = null;
    try {
      final isCorrect = await _repository.verifyPin(pin);
      if (isCorrect) {
        _session.unlock();
        pinState.value = LoadState.loaded;
        return true;
      }
      _failPin(const ZlFieldFailure(ZlFieldIssue.pinIncorrect));
    } on ZlApiException catch (error) {
      _failPin(ZlFieldFailure.server(error.message));
    } catch (_) {
      _failPin(const ZlFieldFailure(ZlFieldIssue.somethingWentWrong));
    }
    return false;
  }

  void _failPin(ZlFieldFailure failure) {
    pinError.value = failure;
    pinErrorCount.value++;
    pinState.value = LoadState.failed;
  }

  @override
  void onClose() {
    reset();
    super.onClose();
  }

  Future<bool> logout() async {
    if (isLoggingOut.value) return false;
    isLoggingOut.value = true;
    try {
      await _session.logout();
      return true;
    } catch (_) {
      isLoggingOut.value = false;
      return false;
    }
  }
}
