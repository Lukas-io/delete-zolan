import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/model/account/delete_reason.dart';

class DeleteAccountController extends GetxController {
  DeleteAccountController(this._repository, this._session);

  final SessionRepository _repository;
  final SessionController _session;

  final Rxn<DeleteReason> reason = Rxn<DeleteReason>();
  final RxString otherText = ''.obs;
  final RxBool isDeleting = false.obs;
  final RxnString pinError = RxnString();
  final RxInt pinErrorCount = 0.obs;

  bool get canContinue {
    final selected = reason.value;
    if (selected == null) return false;
    return !selected.isOthers || otherText.value.trim().isNotEmpty;
  }

  void reset() {
    reason.value = null;
    otherText.value = '';
    resetPin();
  }

  void resetPin() {
    pinError.value = null;
    isDeleting.value = false;
  }

  void clearPinError() => pinError.value = null;

  Future<bool> delete(String pin) async {
    if (isDeleting.value) return false;
    isDeleting.value = true;
    pinError.value = null;
    try {
      await _repository.deleteAccount(pin: pin);
      await _session.end(ZlSessionEndReason.deleted);
      return true;
    } on ZlApiException catch (error) {
      if (error.code.endsSession) return false;
      pinError.value = error.message;
      pinErrorCount.value++;
      return false;
    } finally {
      isDeleting.value = false;
    }
  }
}
