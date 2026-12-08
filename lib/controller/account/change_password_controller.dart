import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/zl_password_policy.dart';
import 'package:zolan/model/common/zl_field_failure.dart';
import 'package:zolan/model/common/zl_notice.dart';

class ChangePasswordController extends GetxController with ZlNotices {
  ChangePasswordController(this._session);

  final SessionRepository _session;
  late final ZlPasswordPolicy _policy = ZlPasswordPolicy(_session);

  final RxBool isSavingPassword = false.obs;
  final Rxn<ZlFieldFailure> currentPasswordError = Rxn<ZlFieldFailure>();
  final Rxn<ZlFieldFailure> newPasswordError = Rxn<ZlFieldFailure>();
  final Rxn<ZlFieldFailure> confirmPasswordError = Rxn<ZlFieldFailure>();

  @override
  void onInit() {
    super.onInit();
    unawaited(_policy.load());
  }

  void clearPasswordErrors() {
    currentPasswordError.value = null;
    newPasswordError.value = null;
    confirmPasswordError.value = null;
  }

  Future<bool> changePassword({required String current, required String next, required String confirm}) async {
    clearPasswordErrors();
    if (!_policy.isSatisfiedBy(next)) {
      newPasswordError.value = const ZlFieldFailure(ZlFieldIssue.passwordTooShort);
      return false;
    }
    if (next != confirm) {
      confirmPasswordError.value = const ZlFieldFailure(ZlFieldIssue.passwordMismatch);
      return false;
    }
    isSavingPassword.value = true;
    try {
      await _session.changePassword(current: current, next: next);
      notify(ZlNoticeKind.passwordChanged);
      return true;
    } on ZlApiException catch (error) {
      currentPasswordError.value = ZlFieldFailure.server(error.message);
      return false;
    } finally {
      isSavingPassword.value = false;
    }
  }
}
