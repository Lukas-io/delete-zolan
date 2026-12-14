import 'package:get/get.dart';
import 'package:zolan/controller/business/kyb_sections/kyb_address_section.dart';
import 'package:zolan/controller/business/kyb_sections/kyb_documents_section.dart';
import 'package:zolan/controller/business/kyb_sections/kyb_owners_section.dart';
import 'package:zolan/controller/business/kyb_sections/kyb_profile_section.dart';
import 'package:zolan/controller/business/kyb_sections/kyb_section.dart';
import 'package:zolan/controller/common/zl_form_errors.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/services/zl_verification_watcher.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';
import 'package:zolan/model/business/business_address.dart';
import 'package:zolan/model/business/business_document.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/business/business_owner.dart';
import 'package:zolan/model/business/business_profile.dart';
import 'package:zolan/model/business/kyb_state.dart';
import 'package:zolan/model/common/load_state.dart';

class KybController extends GetxController with ZlNotices, ZlLoads, ZlFormErrors {
  KybController(this._repository) : _watcher = ZlVerificationWatcher.kyb(_repository) {
    profile = KybProfileSection(_repository);
    address = KybAddressSection(_repository);
    documents = KybDocumentsSection(_repository);
    owners = KybOwnersSection(_repository);
  }

  final BusinessRepository _repository;
  final ZlVerificationWatcher<KybState> _watcher;

  late final KybProfileSection profile;
  late final KybAddressSection address;
  late final KybDocumentsSection documents;
  late final KybOwnersSection owners;

  final Rx<LoadState> loadState = LoadState.idle.obs;
  final Rxn<KybState> kyb = Rxn<KybState>();
  final Rxn<BusinessOptions> options = Rxn<BusinessOptions>();
  final RxInt stepIndex = 0.obs;
  final RxBool isSaving = false.obs;

  KybState get state => kyb.value!;

  List<KybStep> get steps => state.steps;

  String get stepId => steps[stepIndex.value].id;

  bool get isFirstStep => stepIndex.value == 0;

  bool get isLastStep => stepIndex.value == steps.length - 1;

  double get progress => KybStepIds.barFill[stepId] ?? (stepIndex.value + 1) / steps.length;

  KybSection get section => switch (stepId) {
    KybStepIds.businessInfo => profile,
    KybStepIds.address => address,
    KybStepIds.documents => documents,
    _ => owners,
  };

  bool get canContinue => !isSaving.value && section.canContinue;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  @override
  void onClose() {
    _watcher.stop();
    super.onClose();
  }

  Future<bool> load() => trackLoad<_KybSnapshot>(loadState, _fetch, apply: _apply);

  Future<_KybSnapshot> _fetch() async {
    final (options, kyb, profile, address, documents, owners) = await (
      _repository.getOptions(),
      _repository.getKyb(),
      _repository.getProfile(),
      _repository.getAddress(),
      _repository.getDocuments(),
      _repository.getOwners(),
    ).wait;
    return _KybSnapshot(options, kyb, profile, address, documents, owners);
  }

  void _apply(_KybSnapshot snapshot) {
    options.value = snapshot.options;
    profile.hydrate(snapshot.profile);
    address.hydrate(snapshot.address);
    documents.hydrate(snapshot.documents, snapshot.options.documentSlots);
    owners.hydrate(snapshot.owners);
    kyb.value = snapshot.kyb;
    stepIndex.value = _startIndex(snapshot.kyb);
    _watchReview();
  }

  int _startIndex(KybState value) {
    final next = value.nextStep;
    if (next == null) return value.steps.length - 1;
    return value.steps.indexWhere((step) => step.id == next.id);
  }

  bool back() {
    if (isFirstStep) return false;
    resetFieldErrors();
    stepIndex.value--;
    return true;
  }

  Future<bool> next() async {
    if (!canContinue) return false;
    isSaving.value = true;
    resetFieldErrors();
    try {
      await section.save();
      if (isLastStep) {
        kyb.value = await _repository.submitKyb();
        _watchReview();
        return true;
      }
      kyb.value = await _repository.getKyb();
      stepIndex.value++;
      return false;
    } on ZlApiException catch (error) {
      _report(error);
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  Future<bool> addOwner() async {
    if (isSaving.value || !owners.canAddNew) return false;
    resetFieldErrors();
    return _guard(owners.saveDraft);
  }

  Future<bool> removeOwner(String id) => _guard(() => owners.remove(id));

  Future<bool> uploadDocument(String slotId, KycUpload file) => _guard(() => documents.upload(slotId, file));

  Future<bool> removeDocument(String slotId) => _guard(() => documents.remove(slotId));

  Future<bool> _guard(Future<void> Function() action) async {
    try {
      await action();
      return true;
    } on ZlApiException catch (error) {
      _report(error);
      return false;
    }
  }

  void _report(ZlApiException error) {
    if (!applyFieldErrors(error)) notifyFailure(error);
  }

  void _watchReview() {
    if (state.status == KybStatus.inReview) _watcher.start((latest) => kyb.value = latest);
  }
}

class _KybSnapshot {
  const _KybSnapshot(this.options, this.kyb, this.profile, this.address, this.documents, this.owners);

  final BusinessOptions options;
  final KybState kyb;
  final BusinessProfile profile;
  final BusinessAddress? address;
  final List<BusinessDocument> documents;
  final List<BusinessOwner> owners;
}
