import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/auth/login_credentials.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

class LoginController extends GetxController {
  LoginController(this._repository, this._session);

  final SessionRepository _repository;
  final SessionController _session;

  final RxString identifier = ''.obs;
  final RxString password = ''.obs;
  final Rx<LoadState> loginState = LoadState.idle.obs;
  final Rxn<ZlFieldFailure> loginError = Rxn<ZlFieldFailure>();

  LoginCredentials get credentials => LoginCredentials(identifier: identifier.value, password: password.value);

  bool get isLoggingIn => loginState.value == LoadState.loading;

  bool get canSubmit => credentials.isValid && !isLoggingIn;

  void setIdentifier(String value) {
    identifier.value = value;
    loginError.value = null;
  }

  void setPassword(String value) {
    password.value = value;
    loginError.value = null;
  }

  Future<bool> submit() async {
    if (!canSubmit) return false;
    loginState.value = LoadState.loading;
    loginError.value = null;
    try {
      // TODO(api): login takes an email only, the screen also accepts a phone number
      final result = await _repository.login(email: identifier.value.trim(), password: password.value);
      final profile = result.user;
      if (profile == null) {
        // TODO(design): N1 emailed sign in code screen
        loginError.value = const ZlFieldFailure(ZlFieldIssue.somethingWentWrong);
        loginState.value = LoadState.failed;
        return false;
      }
      _session.signedIn(profile);
      password.value = '';
      loginState.value = LoadState.loaded;
      return true;
    } on ZlApiException catch (error) {
      loginError.value = ZlFieldFailure.server(error.message);
    } on Object {
      loginError.value = const ZlFieldFailure(ZlFieldIssue.somethingWentWrong);
    }
    loginState.value = LoadState.failed;
    return false;
  }

  @override
  void onClose() {
    password.value = '';
    super.onClose();
  }
}
