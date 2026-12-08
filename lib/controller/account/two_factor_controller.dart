import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/zl_two_factor_key.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/account/two_factor_setup.dart';
import 'package:zolan/model/common/load_state.dart';

class TwoFactorController extends GetxController {
  TwoFactorController(this._users, this._session);

  final UserRepository _users;
  final SessionController _session;
  final ZlTwoFactorKey key = ZlTwoFactorKey();

  final Rxn<TwoFactorSetup> setup = Rxn<TwoFactorSetup>();
  final Rx<LoadState> setupState = LoadState.idle.obs;
  final RxBool isVerifying = false.obs;
  final RxnString codeError = RxnString();
  final RxInt codeFailures = 0.obs;
  final RxBool isDeactivating = false.obs;

  bool get isEnabled => _session.user.value?.isAuthenticatorEnabled ?? false;

  Future<void> startSetup() async {
    setupState.value = LoadState.loading;
    try {
      setup.value = await _users.startTwoFactorSetup();
      setupState.value = LoadState.loaded;
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
      setupState.value = LoadState.failed;
    }
  }

  Future<bool> deactivate() async {
    if (isDeactivating.value) return false;
    isDeactivating.value = true;
    try {
      _session.updateUser(await _users.disableTwoFactor());
      return true;
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
      return false;
    } finally {
      isDeactivating.value = false;
    }
  }

  void clearCodeError() => codeError.value = null;

  Future<bool> verify(String code) async {
    if (isVerifying.value) return false;
    isVerifying.value = true;
    codeError.value = null;
    try {
      _session.updateUser(await _users.confirmTwoFactor(code));
      return true;
    } on ZlApiException catch (error) {
      codeError.value = error.message;
      codeFailures.value++;
      return false;
    } finally {
      isVerifying.value = false;
    }
  }

  @override
  void onClose() {
    key.dispose();
    super.onClose();
  }
}
