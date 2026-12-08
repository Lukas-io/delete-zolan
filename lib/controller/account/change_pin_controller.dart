import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/zl_pin_entry_flow.dart';
import 'package:zolan/model/account/pin_step.dart';
import 'package:zolan/model/common/zl_field_failure.dart';
import 'package:zolan/model/common/zl_notice.dart';

class ChangePinController extends GetxController with ZlNotices {
  ChangePinController(this._session);

  final SessionRepository _session;

  final Rx<PinStep> pinStep = PinStep.current.obs;
  final RxBool isCheckingPin = false.obs;
  final ZlPinEntryFlow _entry = ZlPinEntryFlow();
  String _currentPin = '';

  Rxn<ZlFieldFailure> get pinError => _entry.error;

  RxInt get pinErrorCount => _entry.errorCount;

  void clearPinError() => _entry.clearError();

  Future<bool> submitPin(String pin) async {
    _entry.clearError();
    switch (pinStep.value) {
      case PinStep.current:
        return _verifyCurrent(pin);
      case PinStep.created:
        _entry.start(pin);
        pinStep.value = PinStep.confirm;
        return false;
      case PinStep.confirm:
        return _confirm(pin);
    }
  }

  Future<bool> _verifyCurrent(String pin) async {
    isCheckingPin.value = true;
    try {
      final isValid = await _session.verifyPin(pin);
      if (!isValid) {
        _entry.reject(const ZlFieldFailure(ZlFieldIssue.pinIncorrect));
        return false;
      }
      _currentPin = pin;
      pinStep.value = PinStep.created;
      return false;
    } on ZlApiException catch (error) {
      _entry.reject(ZlFieldFailure.server(error.message));
      return false;
    } finally {
      isCheckingPin.value = false;
    }
  }

  Future<bool> _confirm(String pin) async {
    isCheckingPin.value = true;
    try {
      final result = await _entry.confirm(pin, (next) => _session.changePin(current: _currentPin, next: next));
      switch (result) {
        case ZlPinEntryResult.committed:
          notify(ZlNoticeKind.pinChanged);
          return true;
        case ZlPinEntryResult.failed:
          _entry.reject(ZlFieldFailure.server(_entry.failure!.message));
          return false;
        case ZlPinEntryResult.mismatch:
          return false;
      }
    } finally {
      isCheckingPin.value = false;
    }
  }

  @override
  void onClose() {
    _currentPin = '';
    _entry.reset();
    super.onClose();
  }
}
