import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/model/common/load_state.dart';

enum OnboardingExit { createAccount, logIn }

class OnboardingController extends GetxController {
  OnboardingController(this._session);

  static const int pageCount = 4;
  static const Duration autoAdvanceInterval = Duration(seconds: 4);

  final SessionController _session;

  final RxInt page = 0.obs;
  final Rx<LoadState> state = LoadState.idle.obs;
  final Rxn<OnboardingExit> exit = Rxn<OnboardingExit>();

  Timer? _timer;
  Duration _pageDuration = Duration.zero;
  bool _isHeld = false;

  bool get isLast => page.value == pageCount - 1;

  bool get isBusy => state.value == LoadState.loading;

  void startAutoAdvance(Duration pageDuration) {
    _pageDuration = pageDuration;
    _schedule();
  }

  void stopAutoAdvance() {
    _pageDuration = Duration.zero;
    _timer?.cancel();
  }

  void hold() {
    _isHeld = true;
    _timer?.cancel();
  }

  void release() {
    _isHeld = false;
    _schedule();
  }

  void select(int index) {
    if (index == page.value || index < 0 || index >= pageCount) return;
    ZlHaptics.selectionChanged();
    _set(index);
  }

  Future<bool> finish(OnboardingExit target) async {
    if (isBusy) return false;
    exit.value = target;
    state.value = LoadState.loading;
    try {
      await _session.completeOnboarding();
      state.value = LoadState.loaded;
      return true;
    } catch (_) {
      state.value = LoadState.failed;
      exit.value = null;
      return false;
    }
  }

  void _schedule() {
    _timer?.cancel();
    if (_isHeld || isLast || _pageDuration == Duration.zero) return;
    _timer = Timer(autoAdvanceInterval, _advance);
  }

  void _set(int index) {
    page.value = index;
    _schedule();
  }

  void _advance() {
    if (isLast) return;
    _set(page.value + 1);
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }
}
