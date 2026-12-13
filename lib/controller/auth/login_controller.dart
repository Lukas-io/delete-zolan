import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_authenticator_code_entry.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/auth/login_credentials.dart';
import 'package:zolan/model/auth/login_result.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

enum LoginOutcome { failed, signedIn, needsCode }

class LoginController extends GetxController with ZlAuthenticatorCodeEntry {
  LoginController(this._repository, this._session) {
    identifier.value = _session.lastIdentifier;
  }

  final SessionRepository _repository;
  final SessionController _session;

  final RxString identifier = ''.obs;
  final RxString password = ''.obs;
  final Rx<LoadState> loginState = LoadState.idle.obs;
  final Rxn<ZlFieldFailure> loginError = Rxn<ZlFieldFailure>();

  UserProfile? _pending;
  String? _challengeId;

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

  Future<LoginOutcome> submit() async {
    if (!canSubmit) return LoginOutcome.failed;
    loginState.value = LoadState.loading;
    loginError.value = null;
    try {
      // TODO(api): GAPS S107, login takes an email only, the screen also accepts a phone number
      final result = await _repository.login(email: identifier.value.trim(), password: password.value);
      loginState.value = LoadState.loaded;
      return _outcomeOf(result);
    } on ZlApiException catch (error) {
      loginError.value = ZlFieldFailure.server(error.message);
    } on Object {
      loginError.value = const ZlFieldFailure(ZlFieldIssue.somethingWentWrong);
    }
    loginState.value = LoadState.failed;
    return LoginOutcome.failed;
  }

  LoginOutcome _outcomeOf(LoginResult result) {
    final profile = result.user;
    if (profile != null) {
      _pending = profile;
      return LoginOutcome.signedIn;
    }
    if (result.method == LoginChallengeMethod.authenticator) {
      _challengeId = result.challengeId;
      return LoginOutcome.needsCode;
    }
    // TODO(design): N1 emailed sign in code screen
    loginError.value = const ZlFieldFailure(ZlFieldIssue.somethingWentWrong);
    loginState.value = LoadState.failed;
    return LoginOutcome.failed;
  }

  @override
  Future<void> submitCode(String code) async {
    _pending = await _repository.verifyLoginCode(
      email: identifier.value.trim(),
      challengeId: _challengeId ?? '',
      code: code,
    );
  }

  void completeSignIn() {
    final profile = _pending;
    if (profile == null) return;
    _pending = null;
    _session.signedIn(profile);
    password.value = '';
  }

  @override
  void onClose() {
    password.value = '';
    super.onClose();
  }
}
