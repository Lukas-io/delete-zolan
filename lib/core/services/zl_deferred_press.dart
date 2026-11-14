import 'package:get/get.dart';

class ZlDeferredPress {
  Worker? _waiting;

  bool get isWaiting => _waiting != null;

  void run({required RxBool isBusy, required bool Function() canProceed, required void Function() proceed}) {
    if (!isBusy.value) {
      if (canProceed()) proceed();
      return;
    }
    if (isWaiting) return;
    _waiting = once(isBusy, (_) {
      _waiting = null;
      if (canProceed()) proceed();
    }, condition: () => !isBusy.value);
  }

  void cancel() {
    _waiting?.dispose();
    _waiting = null;
  }
}
