import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/model/account/delete_reason.dart';
import 'package:zolan/model/common/zl_field_failure.dart';

class DeleteAccountController extends GetxController {
  DeleteAccountController(this._repository, this._session);

  final SessionRepository _repository;
  final SessionController _session;

  final RxList<DeleteReason> reasons = <DeleteReason>[].obs;
  final Rxn<DeleteReason> reason = Rxn<DeleteReason>();
  final RxString otherText = ''.obs;
  final RxBool isDeleting = false.obs;
  final Rxn<ZlFieldFailure> pinError = Rxn<ZlFieldFailure>();

  bool get canContinue {
    final selected = reason.value;
    if (selected == null) return false;
    return !selected.isOthers || otherText.value.trim().isNotEmpty;
  }

  Future<void> loadReasons() async {
    if (reasons.isNotEmpty) return;
    try {
      reasons.assignAll(await _repository.getDeleteReasons());
    } on ZlApiException catch (error) {
      pinError.value = ZlFieldFailure.server(error.message);
    }
  }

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
      pinError.value = ZlFieldFailure.server(error.message);
      return false;
    } finally {
      isDeleting.value = false;
    }
  }
}
