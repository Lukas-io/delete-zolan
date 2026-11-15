import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/notification_prefs.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/transaction/app_notification.dart';

abstract interface class UserRepository {
  Future<UserProfile> getProfile();

  Future<UserProfile> updateProfile(UserProfile profile);

  Future<KycStatus> getKycStatus();

  Future<KycStatus> submitKyc({
    required String documentType,
    required String idNumber,
    String? dateOfBirth,
    String? address,
    String? documentPath,
    String? selfiePath,
  });

  Future<NotificationPrefs> getNotificationPrefs();

  Future<NotificationPrefs> updateNotificationPrefs(NotificationPrefs prefs);

  Future<List<Beneficiary>> getBeneficiaries({PaymentChannel? channel});

  Future<Beneficiary> addBeneficiary(Beneficiary beneficiary);

  Future<Beneficiary> updateBeneficiary(Beneficiary beneficiary);

  Future<void> deleteBeneficiary(String id);
}

class MockUserRepository implements UserRepository {
  MockUserRepository(this._store, this._ledger);

  final MockAccountStore _store;
  final MockLedger _ledger;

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
    _store.user = profile.copyWith(kycStatus: _store.user.kycStatus);
    return _store.user;
  }

  @override
  Future<KycStatus> getKycStatus() async {
    await MockLatency.wait();
    return _store.user.kycStatus;
  }

  @override
  Future<KycStatus> submitKyc({
    required String documentType,
    required String idNumber,
    String? dateOfBirth,
    String? address,
    String? documentPath,
    String? selfiePath,
  }) async {
    await MockLatency.wait(MockCall.action);
    if (idNumber.trim().length < 5) {
      throw const ZlApiException(
        'The ID number looks too short. Check it and try again.',
      );
    }
    final current = _store.user.kycStatus;
    if (current != KycStatus.unverified) return current;
    _store.user = _store.user.copyWith(kycStatus: KycStatus.pending);
    Future<void>.delayed(const Duration(seconds: 10), _verify);
    return KycStatus.pending;
  }

  @override
  Future<NotificationPrefs> getNotificationPrefs() async {
    await MockLatency.wait();
    return _store.prefs;
  }

  @override
  Future<NotificationPrefs> updateNotificationPrefs(
    NotificationPrefs prefs,
  ) async {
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
    final saved = beneficiary.copyWith(
      id: _store.nextBeneficiaryId(),
      createdAt: DateTime.now(),
    );
    _store.beneficiaries.insert(0, saved);
    return saved;
  }

  @override
  Future<Beneficiary> updateBeneficiary(Beneficiary beneficiary) async {
    await MockLatency.wait(MockCall.action);
    final index = _store.beneficiaries.indexWhere(
      (item) => item.id == beneficiary.id,
    );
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

  void _verify() {
    if (_store.user.kycStatus != KycStatus.pending) return;
    _store.user = _store.user.copyWith(kycStatus: KycStatus.verified);
    _ledger.addNotification(
      title: 'Identity verified',
      kind: NotificationKind.verified,
    );
  }
}
