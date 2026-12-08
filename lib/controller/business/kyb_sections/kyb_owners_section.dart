import 'package:get/get.dart';
import 'package:zolan/controller/business/kyb_sections/kyb_section.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';
import 'package:zolan/model/business/business_document.dart';
import 'package:zolan/model/business/business_owner.dart';
import 'package:zolan/model/business/owner_draft.dart';

class KybOwnersSection implements KybSection {
  KybOwnersSection(this._repository);

  static const String idDocumentSlot = 'owner_id';

  final BusinessRepository _repository;

  final RxList<BusinessOwner> owners = <BusinessOwner>[].obs;
  final Rx<OwnerDraft> draft = _blankDraft().obs;
  final RxInt formRevision = 0.obs;

  static OwnerDraft _blankDraft() => OwnerDraft(phoneDialCode: ZlCountries.to.defaultCountry.dial);

  void hydrate(List<BusinessOwner> saved) => owners.assignAll(saved);

  void change(OwnerDraft value) => draft.value = value;

  void attachIdDocument(KycUpload file) {
    draft.value = draft.value.copyWith(
      idDocument: BusinessDocument(
        slotId: idDocumentSlot,
        fileName: file.name,
        sizeBytes: file.sizeBytes,
        path: file.path,
      ),
    );
  }

  void removeIdDocument() => draft.value = draft.value.copyWith(clearIdDocument: true);

  void edit(BusinessOwner owner) => _reset(OwnerDraft.from(owner));

  bool get canAddNew => draft.value.isComplete;

  @override
  bool get canContinue => draft.value.isComplete || (draft.value.isPristine && owners.isNotEmpty);

  Future<void> saveDraft() async {
    final current = draft.value;
    if (current.isPristine) return;
    final owner = current.toOwner();
    final saved = current.isEditing ? await _repository.updateOwner(owner) : await _repository.addOwner(owner);
    final index = owners.indexWhere((item) => item.id == saved.id);
    index < 0 ? owners.add(saved) : owners[index] = saved;
    _reset(_blankDraft());
  }

  Future<void> remove(String id) async {
    await _repository.removeOwner(id);
    owners.removeWhere((owner) => owner.id == id);
    if (draft.value.id == id) _reset(_blankDraft());
  }

  @override
  Future<void> save() => saveDraft();

  void _reset(OwnerDraft value) {
    draft.value = value;
    formRevision.value++;
  }
}
