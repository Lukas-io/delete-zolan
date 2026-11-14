import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/account/delete_reason.dart';

class DeleteAccountController extends GetxController {
  DeleteAccountController(this._repository, this._session);

  final SessionRepository _repository;
  final SessionController _session;

  final Rxn<DeleteReason> reason = Rxn<DeleteReason>();
  final RxString otherText = ''.obs;
  final RxString confirmation = ''.obs;
  final RxBool isDeleting = false.obs;

  bool get canContinue {
    final selected = reason.value;
    if (selected == null) return false;
    return !selected.isOthers || otherText.value.trim().isNotEmpty;
  }

  bool get isConfirmed => confirmation.value.trim().toLowerCase() == AccountCopy.deleteKeyword;

  void reset() {
    reason.value = null;
    otherText.value = '';
    confirmation.value = '';
  }

  Future<bool> delete() async {
    if (!isConfirmed || isDeleting.value) return false;
    isDeleting.value = true;
    try {
      await _repository.deleteAccount();
      await _session.logout();
      return true;
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
      return false;
    } finally {
      isDeleting.value = false;
    }
  }
}
