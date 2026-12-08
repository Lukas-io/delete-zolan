import 'package:zolan/model/account/address_update.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/next_of_kin.dart';
import 'package:zolan/model/account/notification_channel.dart';
import 'package:zolan/model/account/two_factor_setup.dart';
import 'package:zolan/model/account/user_address.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/kyc/kyc_form.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/model/common/payment_channel.dart';

abstract interface class UserRepository {
  Future<UserProfile> getProfile();

  Future<UserProfile> updateProfile(UserProfile profile);

  Future<KycState> getKyc();

  Future<KycFormSpec> getKycForm(KycLevelKind kind);

  Future<KycState> submitKyc(KycLevelKind kind, KycAnswers answers);

  Future<AddressUpdate> updateAddress(UserAddress address);

  Future<UserProfile> updateNextOfKin(NextOfKin nextOfKin);

  Future<UserProfile> updatePhoto(String path);

  Future<List<NotificationChannel>> getNotificationChannels();

  Future<List<NotificationChannel>> setNotificationChannel(String id, {required bool isOn});

  Future<TwoFactorSetup> startTwoFactorSetup();

  Future<UserProfile> confirmTwoFactor(String code);

  Future<UserProfile> disableTwoFactor();

  Future<List<Beneficiary>> getBeneficiaries({PaymentChannel? channel});

  Future<Beneficiary> addBeneficiary(Beneficiary beneficiary);

  Future<Beneficiary> updateBeneficiary(Beneficiary beneficiary);

  Future<void> deleteBeneficiary(String id);
}
