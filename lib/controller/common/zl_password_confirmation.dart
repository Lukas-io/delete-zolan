import 'package:get/get.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

mixin ZlPasswordConfirmation on GetxController {
  final RxString password = ''.obs;
  final RxString confirmPassword = ''.obs;

  bool get passwordsMatch => password.value == confirmPassword.value;

  bool get showsMismatch =>
      confirmPassword.value.isNotEmpty && !passwordsMatch && confirmPassword.value.length >= password.value.length;

  ZlFieldFailure? get confirmPasswordError {
    return showsMismatch ? const ZlFieldFailure(ZlFieldIssue.passwordMismatch) : null;
  }

  void clearPasswords() {
    password.value = '';
    confirmPassword.value = '';
  }
}
