import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_kyc.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/next_of_kin.dart';
import 'package:zolan/model/account/notification_prefs.dart';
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

  Future<UserProfile> updateAddress(UserAddress address);

  Future<UserProfile> updateNextOfKin(NextOfKin nextOfKin);

  Future<UserProfile> updatePhoto(String path);

  Future<NotificationPrefs> getNotificationPrefs();

  Future<NotificationPrefs> updateNotificationPrefs(NotificationPrefs prefs);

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
  Future<UserProfile> updateAddress(UserAddress address) async {
    // TODO(api): S14 draft 34, no address endpoint
    await MockLatency.wait(MockCall.action);
    _store.user = _store.user.copyWith(address: address);
    return _store.user;
  }

  @override
  Future<UserProfile> updateNextOfKin(NextOfKin nextOfKin) async {
    // TODO(api): S14 draft 34, no next of kin endpoint
    await MockLatency.wait(MockCall.action);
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
  Future<NotificationPrefs> getNotificationPrefs() async {
    await MockLatency.wait();
    return _store.prefs;
  }

  @override
  Future<NotificationPrefs> updateNotificationPrefs(NotificationPrefs prefs) async {
    await MockLatency.wait(MockCall.action);
    _store.prefs = prefs;
    return prefs;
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
      throw const ZlApiException('Recipient name is required.');
    }
    final duplicate = _store.beneficiaries.any(
      (item) =>
          item.channel == beneficiary.channel &&
          item.identifier.isNotEmpty &&
          item.identifier == beneficiary.identifier,
    );
    if (duplicate) {
      throw const ZlApiException('This recipient is already saved.');
    }
    final saved = beneficiary.copyWith(id: _store.nextBeneficiaryId(), createdAt: DateTime.now());
    _store.beneficiaries.insert(0, saved);
    return saved;
  }

  @override
  Future<Beneficiary> updateBeneficiary(Beneficiary beneficiary) async {
    await MockLatency.wait(MockCall.action);
    final index = _store.beneficiaries.indexWhere((item) => item.id == beneficiary.id);
    if (index < 0) throw const ZlApiException('Recipient not found.');
    _store.beneficiaries[index] = beneficiary;
    return beneficiary;
  }

  @override
  Future<void> deleteBeneficiary(String id) async {
    await MockLatency.wait(MockCall.action);
    final before = _store.beneficiaries.length;
    _store.beneficiaries.removeWhere((item) => item.id == id);
    if (_store.beneficiaries.length == before) {
      throw const ZlApiException('Recipient not found.');
    }
  }
}
