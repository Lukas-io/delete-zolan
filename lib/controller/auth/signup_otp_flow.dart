import 'package:get/get.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/zl_resend_countdown.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

class SignupOtpFlow {
  SignupOtpFlow(this._repository, this._destination);

  final SessionRepository _repository;
  final String Function() _destination;

  final RxnInt length = RxnInt();
  final Rx<LoadState> requestState = LoadState.idle.obs;
  final Rx<LoadState> verifyState = LoadState.idle.obs;
  final Rxn<ZlFieldFailure> error = Rxn<ZlFieldFailure>();
  final RxInt failures = 0.obs;
  final ZlResendCountdown resend = ZlResendCountdown();

  ZlApiException? failure;

  void clearError() => error.value = null;

  Future<bool> request() async {
    failure = null;
    requestState.value = LoadState.loading;
    try {
      final request = await _repository.requestOtp(_destination());
      length.value = request.length;
      requestState.value = LoadState.loaded;
      resend.start();
      return true;
    } on ZlApiException catch (error) {
      failure = error;
      requestState.value = LoadState.failed;
      return false;
    }
  }

  Future<bool> requestAgain() async {
    if (resend.isActive) return false;
    return request();
  }

  // TODO(design): N2 wrong or expired code, email already used and too many attempts show inline text only
  Future<bool> verify(String code) async {
    failure = null;
    verifyState.value = LoadState.loading;
    try {
      final isValid = await _repository.verifyOtp(destination: _destination(), code: code);
      if (!isValid) {
        error.value = const ZlFieldFailure(ZlFieldIssue.otpInvalid);
        failures.value++;
        verifyState.value = LoadState.failed;
        return false;
      }
      error.value = null;
      verifyState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      failure = error;
      verifyState.value = LoadState.failed;
      return false;
    }
  }
}
