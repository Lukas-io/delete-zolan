import 'package:get/get.dart';
import 'package:zolan/core/validation/zl_email.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

mixin ZlEmailEntry on GetxController {
  final RxString email = ''.obs;
  final RxBool isEmailTouched = false.obs;
  final Rxn<ZlFieldFailure> emailServerError = Rxn<ZlFieldFailure>();

  String get trimmedEmail => email.value.trim();

  bool get isEmailValid => ZlEmail.isValid(trimmedEmail);

  bool get isEmailAccepted => isEmailValid && emailServerError.value == null;

  ZlFieldFailure? get emailError {
    if (emailServerError.value != null) return emailServerError.value;
    if (isEmailTouched.value && email.value.isNotEmpty && !isEmailValid) {
      return const ZlFieldFailure(ZlFieldIssue.emailInvalid);
    }
    return null;
  }

  void setEmail(String value) {
    email.value = value;
    isEmailTouched.value = false;
    emailServerError.value = null;
  }

  void touchEmail() => isEmailTouched.value = true;
}
