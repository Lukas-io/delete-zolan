import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_kyc.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/validation/zl_email.dart';
import 'package:zolan/model/account/address_update.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/next_of_kin.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/model/account/notification_channel.dart';
import 'package:zolan/model/account/two_factor_setup.dart';
import 'package:zolan/model/account/user_address.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/kyc/kyc_form.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/core/data/mock_copy.dart';
import 'package:zolan/core/data/mock_identity.dart';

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

class MockUserRepository implements UserRepository {
  MockUserRepository(this._store, MockLedger ledger) : _kyc = MockKyc(_store, ledger);

  final MockAccountStore _store;
  final MockKyc _kyc;

  @override
  Future<UserProfile> getProfile() async {
    await MockLatency.wait();
    return _store.user;
  }

  @override
  Future<UserProfile> updateProfile(UserProfile profile) async {
    await MockLatency.wait(MockCall.action);
    if (profile.firstName.trim().isEmpty) {
      throw const ZlApiException('First name cannot be empty.');
    }
    _store.user = _store.user.copyWith(
      firstName: profile.firstName,
      lastName: profile.lastName,
      username: profile.username,
      phoneNumber: profile.phoneNumber,
    );
    return _store.user;
  }

  @override
  Future<AddressUpdate> updateAddress(UserAddress address) async {
    // TODO(api): S14 draft 34, no address endpoint
    // TODO(api): GAPS S80 the address change sends proof of address back to review
    await MockLatency.wait(MockCall.action);
    if (!RegExp(r'^[A-Za-z0-9][A-Za-z0-9 -]{2,9}$').hasMatch(address.postalCode)) {
      throw const ZlApiException(
        MockCopy.postalCodeInvalid,
        code: ZlErrorCode.validation,
        statusCode: 400,
        fieldErrors: [ZlFieldError(field: 'postalCode', message: MockCopy.postalCodeInvalid)],
      );
    }
    _store.user = _store.user.copyWith(address: address);
    return AddressUpdate(profile: _store.user, kyc: _kyc.reopenAddressReview());
  }

  @override
  Future<UserProfile> updateNextOfKin(NextOfKin nextOfKin) async {
    // TODO(api): S14 draft 34, no next of kin endpoint
    await MockLatency.wait(MockCall.action);
    final errors = [
      if (!ZlEmail.isValid(nextOfKin.email))
        const ZlFieldError(field: 'email', message: MockCopy.nextOfKinEmailInvalid),
      if (!RegExp(r'^\+?\d{7,15}$').hasMatch(nextOfKin.phone.replaceAll(RegExp(r'[\s-]'), '')))
        const ZlFieldError(field: 'phone', message: MockCopy.nextOfKinPhoneInvalid),
    ];
    if (errors.isNotEmpty) {
      throw ZlApiException(errors.first.message, code: ZlErrorCode.validation, statusCode: 400, fieldErrors: errors);
    }
    _store.user = _store.user.copyWith(nextOfKin: nextOfKin);
    return _store.user;
  }

  @override
  Future<UserProfile> updatePhoto(String path) async {
    // TODO(api): S14 draft 34, no profile photo endpoint
    await MockLatency.wait(MockCall.action);
    _store.user = _store.user.copyWith(photoPath: path);
    return _store.user;
  }

  @override
  Future<KycState> getKyc() async {
    await MockLatency.wait();
    return _kyc.state();
  }

  @override
  Future<KycFormSpec> getKycForm(KycLevelKind kind) async {
    await MockLatency.wait();
    return _kyc.form(kind);
  }

  @override
  Future<KycState> submitKyc(KycLevelKind kind, KycAnswers answers) => _kyc.submit(kind, answers);

  @override
  Future<List<NotificationChannel>> getNotificationChannels() async {
    // TODO(api): GAPS S22 notification channels have no endpoint
    await MockLatency.wait();
    return _channels();
  }

  @override
  Future<List<NotificationChannel>> setNotificationChannel(String id, {required bool isOn}) async {
    await MockLatency.wait(MockCall.action);
    _store.notificationChannelState[id] = isOn;
    return _channels();
  }

  List<NotificationChannel> _channels() {
    final user = _store.user;
    final at = user.email.indexOf('@');
    final email = '${user.email[0]}******${user.email.substring(at)}';
    final phone = '*****${user.phoneNumber.substring(user.phoneNumber.length - 4)}';
    final details = {'email': email, 'both': MockIdentity.bothChannelsDetail, 'sms': phone};
    return [
      for (final id in details.keys)
        NotificationChannel(
          id: id,
          title: MockIdentity.channelTitles[id]!,
          detail: details[id]!,
          isOn: _store.notificationChannelState[id] ?? false,
        ),
    ];
  }

  @override
  Future<TwoFactorSetup> startTwoFactorSetup() async {
    // TODO(api): GAPS S21 authenticator two-factor setup has no endpoint
    await MockLatency.wait(MockCall.action);
    return _store.beginTwoFactorSetup();
  }

  @override
  Future<UserProfile> confirmTwoFactor(String code) async {
    // TODO(api): GAPS S21 authenticator two-factor verification has no endpoint
    await MockLatency.wait(MockCall.action);
    final isValid = RegExp(r'^\d{6}$').hasMatch(code) && !MockSwitches.twoFactorInvalidCode.value;
    if (!isValid || !_store.hasPendingTwoFactor) {
      throw const ZlApiException(MockCopy.twoFactorCodeIncorrect);
    }
    _store.user = _store.user.copyWith(isAuthenticatorEnabled: true);
    return _store.user;
  }

  @override
  Future<UserProfile> disableTwoFactor() async {
    // TODO(api): GAPS S55 turning authenticator two-factor off has no endpoint
    await MockLatency.wait(MockCall.action);
    _store.user = _store.user.copyWith(isAuthenticatorEnabled: false);
    return _store.user;
  }

  @override
  Future<List<Beneficiary>> getBeneficiaries({PaymentChannel? channel}) async {
    await MockLatency.wait(MockCall.list);
    final items = channel == null
        ? _store.beneficiaries
        : _store.beneficiaries.where((item) => item.channel == channel);
    return List<Beneficiary>.unmodifiable(items);
  }

  @override
  Future<Beneficiary> addBeneficiary(Beneficiary beneficiary) async {
    await MockLatency.wait(MockCall.action);
    if (beneficiary.name.trim().isEmpty) {
      throw const ZlApiException(MockCopy.recipientNameRequired);
    }
    final duplicate = _store.beneficiaries.any(
      (item) =>
          item.channel == beneficiary.channel &&
          item.identifier.isNotEmpty &&
          item.identifier == beneficiary.identifier,
    );
    if (duplicate) {
      throw const ZlApiException(MockCopy.recipientDuplicate);
    }
    final saved = beneficiary.copyWith(id: _store.nextBeneficiaryId(), createdAt: DateTime.now());
    _store.beneficiaries.insert(0, saved);
    return saved;
  }

  @override
  Future<Beneficiary> updateBeneficiary(Beneficiary beneficiary) async {
    await MockLatency.wait(MockCall.action);
    final index = _store.beneficiaries.indexWhere((item) => item.id == beneficiary.id);
    if (index < 0) throw const ZlApiException(MockCopy.recipientNotFound);
    _store.beneficiaries[index] = beneficiary;
    return beneficiary;
  }

  @override
  Future<void> deleteBeneficiary(String id) async {
    await MockLatency.wait(MockCall.action);
    final before = _store.beneficiaries.length;
    _store.beneficiaries.removeWhere((item) => item.id == id);
    if (_store.beneficiaries.length == before) {
      throw const ZlApiException(MockCopy.recipientNotFound);
    }
  }
}
