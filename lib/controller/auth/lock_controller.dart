import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

class LockController extends GetxController {
  LockController(this._repository, this._session) : _biometrics = Get.find<ZlBiometrics>();

  final SessionRepository _repository;
  final SessionController _session;
  final ZlBiometrics _biometrics;

  final Rx<LoadState> pinState = LoadState.idle.obs;
  final Rxn<ZlFieldFailure> pinError = Rxn<ZlFieldFailure>();
  final RxInt pinErrorCount = 0.obs;
  final RxBool isLoggingOut = false.obs;
  final RxBool canUseBiometrics = false.obs;
  final RxBool isCheckingBiometrics = false.obs;

  bool get isVerifyingPin => pinState.value == LoadState.loading;

  ZlBiometricKind get biometricKind => _biometrics.kind.value;

  String get biometricLabel => ZlL10n.strings.lockUnlockWith(_biometrics.kind.value.label);

  void clearPinError() => pinError.value = null;

  Future<void> prepareBiometrics() async {
    canUseBiometrics.value = await _biometrics.isUsable();
  }

  Future<bool> unlockWithBiometrics() async {
    if (!canUseBiometrics.value || isCheckingBiometrics.value || isVerifyingPin) return false;
    isCheckingBiometrics.value = true;
    try {
      final isMatch = await _biometrics.authenticate(ZlL10n.strings.lockUnlockReason);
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
    } on Object {
      _failPin(const ZlFieldFailure(ZlFieldIssue.somethingWentWrong));
    }
    return false;
  }

  void _failPin(ZlFieldFailure failure) {
    pinError.value = failure;
    pinErrorCount.value++;
    pinState.value = LoadState.failed;
  }

  Future<bool> logout() async {
    if (isLoggingOut.value) return false;
    isLoggingOut.value = true;
    try {
      await _session.logout();
      return true;
    } on Object {
      isLoggingOut.value = false;
      return false;
    }
  }
}
