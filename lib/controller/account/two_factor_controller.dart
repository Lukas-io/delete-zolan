import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_authenticator_code_entry.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/zl_two_factor_key.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/account/two_factor_setup.dart';
import 'package:zolan/model/common/load_state.dart';

class TwoFactorController extends GetxController with ZlAuthenticatorCodeEntry {
  TwoFactorController(this._users, this._session);

  final UserRepository _users;
  final SessionController _session;
  final ZlTwoFactorKey key = ZlTwoFactorKey();

  final Rxn<TwoFactorSetup> setup = Rxn<TwoFactorSetup>();
  final Rx<LoadState> setupState = LoadState.idle.obs;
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

  @override
  Future<void> submitCode(String code) async => _session.updateUser(await _users.confirmTwoFactor(code));

  @override
  void onClose() {
    key.dispose();
    super.onClose();
  }
}
