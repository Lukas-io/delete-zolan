import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';

mixin ZlAuthenticatorCodeEntry on GetxController {
  final RxBool isVerifying = false.obs;
  final RxnString codeError = RxnString();

  Future<void> submitCode(String code);

  void clearCodeError() => codeError.value = null;

  Future<bool> verify(String code) async {
    if (isVerifying.value) return false;
    isVerifying.value = true;
    codeError.value = null;
    try {
      await submitCode(code);
      return true;
    } on ZlApiException catch (error) {
      codeError.value = error.message;
      return false;
    } finally {
      isVerifying.value = false;
    }
  }
}
