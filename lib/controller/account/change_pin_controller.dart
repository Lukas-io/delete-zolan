import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/pin_step.dart';
import 'package:zolan/model/common/zl_field_failure.dart';
import 'package:zolan/model/common/zl_notice.dart';

class ChangePinController extends GetxController with ZlNotices {
  ChangePinController(this._session);

  final SessionRepository _session;

  final Rx<PinStep> pinStep = PinStep.current.obs;
  final RxBool isCheckingPin = false.obs;
  final Rxn<ZlFieldFailure> pinError = Rxn<ZlFieldFailure>();
  final RxInt pinErrorCount = 0.obs;
  String _currentPin = '';
  String _createdPin = '';

  void clearPinError() => pinError.value = null;

  Future<bool> submitPin(String pin) async {
    pinError.value = null;
    switch (pinStep.value) {
      case PinStep.current:
        return _verifyCurrent(pin);
      case PinStep.created:
        _createdPin = pin;
        pinStep.value = PinStep.confirm;
        return false;
      case PinStep.confirm:
        return _confirm(pin);
    }
  }

  void _failPin(ZlFieldFailure failure) {
    pinError.value = failure;
    pinErrorCount.value++;
  }

  Future<bool> _verifyCurrent(String pin) async {
    isCheckingPin.value = true;
    try {
      final isValid = await _session.verifyPin(pin);
      if (!isValid) {
        _failPin(const ZlFieldFailure(ZlFieldIssue.pinIncorrect));
        return false;
      }
      _currentPin = pin;
      pinStep.value = PinStep.created;
      return false;
    } on ZlApiException catch (error) {
      _failPin(ZlFieldFailure.server(error.message));
      return false;
    } finally {
      isCheckingPin.value = false;
    }
  }

  Future<bool> _confirm(String pin) async {
    if (pin != _createdPin) {
      _failPin(const ZlFieldFailure(ZlFieldIssue.pinMismatch));
      return false;
    }
    isCheckingPin.value = true;
    try {
      await _session.changePin(current: _currentPin, next: pin);
      notify(ZlNoticeKind.pinChanged);
      return true;
    } on ZlApiException catch (error) {
      _failPin(ZlFieldFailure.server(error.message));
      return false;
    } finally {
      isCheckingPin.value = false;
    }
  }

  @override
  void onClose() {
    _currentPin = '';
    _createdPin = '';
    super.onClose();
  }
}
