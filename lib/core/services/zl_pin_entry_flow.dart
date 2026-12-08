import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

enum ZlPinEntryResult { mismatch, committed, failed }

class ZlPinEntryFlow {
  final Rxn<ZlFieldFailure> error = Rxn<ZlFieldFailure>();
  final RxInt errorCount = 0.obs;

  ZlApiException? failure;
  String _first = '';

  void start(String pin) {
    _first = pin;
    error.value = null;
  }

  void clearError() => error.value = null;

  void reject(ZlFieldFailure failure) {
    error.value = failure;
    errorCount.value++;
  }

  Future<ZlPinEntryResult> confirm(String pin, Future<void> Function(String pin) commit) async {
    if (pin != _first) {
      reject(const ZlFieldFailure(ZlFieldIssue.pinMismatch));
      return ZlPinEntryResult.mismatch;
    }
    failure = null;
    try {
      await commit(pin);
      _first = '';
      return ZlPinEntryResult.committed;
    } on ZlApiException catch (error) {
      failure = error;
      return ZlPinEntryResult.failed;
    }
  }

  void reset() => _first = '';
}
