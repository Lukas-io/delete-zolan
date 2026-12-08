import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/controller/common/zl_form_errors.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/model/account/address_fields.dart';
import 'package:zolan/model/account/next_of_kin.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/account/user_address.dart';
import 'package:zolan/model/common/zl_notice.dart';

class AccountController extends GetxController with ZlNotices, ZlFormErrors {
  AccountController(this._users, this._session);

  final UserRepository _users;
  final SessionController _session;

  AddressFields? get addressFields {
    final address = _session.user.value?.address;
    if (address == null) return null;
    return AddressFields(
      houseNumber: address.houseNumber,
      street: address.street,
      city: address.city,
      state: address.state,
      postalCode: address.postalCode,
    );
  }

  Future<bool> saveAddress(AddressFields fields) async {
    resetFieldErrors();
    try {
      final update = await _users.updateAddress(
        UserAddress(
          houseNumber: fields.houseNumber,
          street: fields.street,
          city: fields.city,
          state: fields.state,
          postalCode: fields.postalCode,
        ),
      );
      _session.updateUser(update.profile);
      final kyc = update.kyc;
      if (kyc != null) {
        _session.updateKyc(kyc);
        notify(ZlNoticeKind.addressReverification);
      }
      return true;
    } on ZlApiException catch (error) {
      _reject(error);
      return false;
    }
  }

  Future<bool> saveNextOfKin(NextOfKin nextOfKin) => _save(() => _users.updateNextOfKin(nextOfKin));

  Future<bool> savePhoto(String path) => _save(() => _users.updatePhoto(path));

  Future<bool> _save(Future<UserProfile> Function() action) async {
    resetFieldErrors();
    try {
      _session.updateUser(await action());
      return true;
    } on ZlApiException catch (error) {
      _reject(error);
      return false;
    }
  }

  void _reject(ZlApiException error) {
    if (!applyFieldErrors(error)) notifyFailure(error);
  }

  Future<void> refreshProfile() async {
    try {
      _session.updateUser(await _users.getProfile());
    } on ZlApiException catch (error) {
      notifyFailure(error);
    }
  }
}
