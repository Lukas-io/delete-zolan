import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/account/verification_item.dart';

class AccountController extends GetxController {
  AccountController(this._users, this._session);

  final UserRepository _users;
  final SessionController _session;

  Rxn<UserProfile> get profile => _session.user;

  List<VerificationItem> get verification {
    final user = profile.value;
    return user == null ? const [] : VerificationItem.fromKyc(user.kycStatus);
  }

  Future<void> refreshProfile() async {
    try {
      _session.updateUser(await _users.getProfile());
    } on ZlApiException catch (error) {
      ZlToast.error(error.message);
    }
  }
}
