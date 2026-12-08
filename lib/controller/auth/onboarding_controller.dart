import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/services/zl_auto_advance.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/common/load_state.dart';

enum OnboardingExit { createAccount, logIn }

class OnboardingController extends GetxController {
  OnboardingController(this._session);

  final SessionController _session;

  final ZlAutoAdvance autoAdvance = ZlAutoAdvance();
  final RxInt page = 0.obs;
  final Rx<AccountType> side = AccountType.individual.obs;
  final Rx<LoadState> state = LoadState.idle.obs;
  final Rxn<OnboardingExit> exit = Rxn<OnboardingExit>();

  bool get isBusy => state.value == LoadState.loading;

  void selectSide(AccountType value) {
    side.value = value;
    page.value = 0;
  }

  void onPageChanged(int index) {
    page.value = index;
    autoAdvance.reschedule();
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

  @override
  void onClose() {
    autoAdvance.dispose();
    super.onClose();
  }
}
