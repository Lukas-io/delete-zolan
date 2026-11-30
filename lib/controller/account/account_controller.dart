import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/model/account/next_of_kin.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/account/user_address.dart';
import 'package:zolan/model/account/verification_item.dart';

class AccountController extends GetxController with ZlNotices {
  AccountController(this._users, this._session);

  final UserRepository _users;
  final SessionController _session;

  List<VerificationItem> get verification {
    final user = _session.user.value;
    return user == null ? const [] : VerificationItem.fromKyc(user.kyc);
  }

  Future<bool> saveAddress(UserAddress address) => _save(() => _users.updateAddress(address));

  Future<bool> saveNextOfKin(NextOfKin nextOfKin) => _save(() => _users.updateNextOfKin(nextOfKin));

  Future<bool> savePhoto(String path) => _save(() => _users.updatePhoto(path));

  Future<bool> _save(Future<UserProfile> Function() action) async {
    try {
      _session.updateUser(await action());
      return true;
    } on ZlApiException catch (error) {
      notifyFailure(error);
      return false;
    }
  }

  Future<void> refreshProfile() async {
    try {
      _session.updateUser(await _users.getProfile());
    } on ZlApiException catch (error) {
      notifyFailure(error);
    }
  }
}
