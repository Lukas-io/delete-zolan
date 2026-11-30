import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/model/account/verification_item.dart';

class AccountController extends GetxController with ZlNotices {
  AccountController(this._users, this._session);

  final UserRepository _users;
  final SessionController _session;

  List<VerificationItem> get verification {
    final user = _session.user.value;
    return user == null ? const [] : VerificationItem.fromKyc(user.kyc);
  }

  Future<void> refreshProfile() async {
    try {
      _session.updateUser(await _users.getProfile());
    } on ZlApiException catch (error) {
      notifyFailure(error);
    }
  }
}
