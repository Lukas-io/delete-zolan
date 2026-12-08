import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_business_catalog.dart';
import 'package:zolan/core/data/mock_copy.dart';
import 'package:zolan/core/data/mock_kyb_verifier.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/validation/zl_email.dart';
import 'package:zolan/model/business/business_address.dart';
import 'package:zolan/model/business/business_document.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/business/business_owner.dart';
import 'package:zolan/model/business/business_profile.dart';
import 'package:zolan/model/business/kyb_state.dart';

abstract interface class BusinessRepository {
  Future<BusinessOptions> getOptions();

  Future<BusinessProfile> getProfile();

  Future<BusinessProfile> saveProfile(BusinessProfile profile);

  Future<BusinessProfile> updateIndustry(String industryId);

  Future<BusinessAddress?> getAddress();

  Future<BusinessAddress> saveAddress(BusinessAddress address);

  Future<List<BusinessDocument>> getDocuments();

  Future<BusinessDocument> uploadDocument(BusinessDocument document);

  Future<void> removeDocument(String slotId);

  Future<List<BusinessOwner>> getOwners();

  Future<BusinessOwner> addOwner(BusinessOwner owner);

  Future<BusinessOwner> updateOwner(BusinessOwner owner);

  Future<void> removeOwner(String id);

  Future<KybState> getKyb();

  Future<KybState> submitKyb();
}

class MockBusinessRepository implements BusinessRepository {
  MockBusinessRepository(this._store, this._verifier);

  static const double _minimumOwnership = 25;
  static const double _maximumOwnership = 100;

  final MockAccountStore _store;
  final MockKybVerifier _verifier;

  @override
  Future<BusinessOptions> getOptions() async {
    // TODO(api): GAPS BZ2 no endpoint serves the Business option lists
    await MockLatency.wait(MockCall.list);
    return MockBusinessCatalog.options;
  }

  @override
  Future<BusinessProfile> getProfile() async {
    // TODO(api): GAPS BZ1 no business profile endpoint
    await MockLatency.wait();
    return _store.business.profile;
  }

  @override
  Future<BusinessProfile> saveProfile(BusinessProfile profile) async {
    await MockLatency.wait(MockCall.action);
    _requireEditable();
    if (profile.businessName.trim().isEmpty ||
        profile.companyTypeId == null ||
        profile.registrationNumber.trim().isEmpty ||
        profile.industryId == null ||
        profile.phone.trim().isEmpty ||
        profile.annualTurnoverId == null ||
        profile.incomeSourceId == null ||
        profile.monthlyVolumeId == null ||
        profile.payoutCountId == null) {
      throw _invalid(MockCopy.businessFieldsRequired);
    }
    if (!ZlEmail.isValid(profile.email.trim())) throw _invalid(MockCopy.businessEmailInvalid);
    _store.business.profile = profile;
    _store.business.touched = true;
    return profile;
  }

  @override
  Future<BusinessProfile> updateIndustry(String industryId) async {
    // TODO(api): GAPS BZ35 no endpoint edits a single business profile field
    await MockLatency.wait(MockCall.action);
    _requireEditable();
    final isKnown = MockBusinessCatalog.options.industries.any((industry) => industry.id == industryId);
    if (!isKnown) throw _invalid(MockCopy.businessFieldsRequired);
    _store.business.profile = _store.business.profile.copyWith(industryId: industryId);
    _store.business.touched = true;
    return _store.business.profile;
  }

  @override
  Future<BusinessAddress?> getAddress() async {
    // TODO(api): GAPS BZ1 no business address endpoint
    await MockLatency.wait();
    return _store.business.address;
  }

  @override
  Future<BusinessAddress> saveAddress(BusinessAddress address) async {
    await MockLatency.wait(MockCall.action);
    _requireEditable();
    final isComplete =
        address.street.trim().isNotEmpty &&
        address.city.trim().isNotEmpty &&
        address.state.trim().isNotEmpty &&
        address.country.trim().isNotEmpty &&
        address.postalCode.trim().isNotEmpty &&
        address.proofType.isNotEmpty &&
        address.proof != null;
    if (!isComplete) throw _invalid(MockCopy.addressRequired);
    _store.business.address = address;
    _store.business.touched = true;
    return address;
  }

  @override
  Future<List<BusinessDocument>> getDocuments() async {
    // TODO(api): GAPS BZ3 no business document upload endpoint
    await MockLatency.wait(MockCall.list);
    return List.unmodifiable(_store.business.documents.values);
  }

  @override
  Future<BusinessDocument> uploadDocument(BusinessDocument document) async {
    await MockLatency.wait(MockCall.action);
    _requireEditable();
    final isKnown = MockBusinessCatalog.options.documentSlots.any((slot) => slot.id == document.slotId);
    if (!isKnown) throw _invalid(MockCopy.documentSlotUnknown);
    _store.business.documents[document.slotId] = document;
    _store.business.touched = true;
    return document;
  }

  @override
  Future<void> removeDocument(String slotId) async {
    await MockLatency.wait(MockCall.action);
    _requireEditable();
    _store.business.documents.remove(slotId);
  }

  @override
  Future<List<BusinessOwner>> getOwners() async {
    // TODO(api): GAPS BZ1 no owners and directors endpoint
    await MockLatency.wait(MockCall.list);
    return List.unmodifiable(_store.business.owners);
  }

  @override
  Future<BusinessOwner> addOwner(BusinessOwner owner) async {
    await MockLatency.wait(MockCall.action);
    _requireEditable();
    _validateOwner(owner);
    final saved = owner.copyWith(id: _store.business.nextId('own'));
    _store.business.owners.add(saved);
    _store.business.touched = true;
    return saved;
  }

  @override
  Future<BusinessOwner> updateOwner(BusinessOwner owner) async {
    await MockLatency.wait(MockCall.action);
    _requireEditable();
    _validateOwner(owner);
    final index = _store.business.owners.indexWhere((item) => item.id == owner.id);
    if (index < 0) throw const ZlApiException(MockCopy.ownerNotFound, statusCode: 404);
    _store.business.owners[index] = owner;
    return owner;
  }

  @override
  Future<void> removeOwner(String id) async {
    await MockLatency.wait(MockCall.action);
    _requireEditable();
    final before = _store.business.owners.length;
    _store.business.owners.removeWhere((item) => item.id == id);
    if (_store.business.owners.length == before) throw const ZlApiException(MockCopy.ownerNotFound, statusCode: 404);
  }

  @override
  Future<KybState> getKyb() async {
    // TODO(api): GAPS BZ1 no KYB status endpoint
    await MockLatency.wait();
    return _store.business.kyb;
  }

  @override
  Future<KybState> submitKyb() async {
    await MockLatency.wait(MockCall.action);
    if (MockSwitches.kybSubmitFails.value) {
      throw const ZlApiException(MockCopy.kybSubmitFailed, statusCode: 500);
    }
    if (!_store.business.kyb.canSubmit) throw _invalid(MockCopy.kybIncomplete);
    _verifier.startReview();
    return _store.business.kyb;
  }

  void _requireEditable() {
    if (!_store.business.kyb.status.isOpenForEditing) {
      throw const ZlApiException(MockCopy.kybLocked, statusCode: 409);
    }
  }

  void _validateOwner(BusinessOwner owner) {
    final isValid =
        owner.fullName.trim().isNotEmpty &&
        ZlEmail.isValid(owner.email.trim()) &&
        owner.phone.trim().isNotEmpty &&
        owner.residentialAddress.trim().isNotEmpty &&
        owner.ownershipPercent >= _minimumOwnership &&
        owner.ownershipPercent <= _maximumOwnership &&
        owner.idDocument != null;
    if (!isValid) throw _invalid(MockCopy.ownerInvalid);
  }

  ZlApiException _invalid(String message) {
    return ZlApiException(message, code: ZlErrorCode.validation, statusCode: 400);
  }
}
