import 'package:get/get.dart';
import 'package:zolan/controller/business/kyb_sections/kyb_section.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';
import 'package:zolan/model/business/business_document.dart';
import 'package:zolan/model/business/business_option.dart';

class KybDocumentsSection implements KybSection {
  KybDocumentsSection(this._repository);

  final BusinessRepository _repository;

  final RxMap<String, BusinessDocument> documents = <String, BusinessDocument>{}.obs;
  final RxSet<String> busySlots = <String>{}.obs;
  List<BusinessDocumentSlot> slots = const [];

  void hydrate(List<BusinessDocument> uploaded, List<BusinessDocumentSlot> options) {
    slots = options;
    documents.assignAll({for (final document in uploaded) document.slotId: document});
  }

  @override
  bool get canContinue => slots.where((slot) => slot.isRequired).every((slot) => documents.containsKey(slot.id));

  Future<void> upload(String slotId, KycUpload file) async {
    busySlots.add(slotId);
    try {
      documents[slotId] = await _repository.uploadDocument(
        BusinessDocument(slotId: slotId, fileName: file.name, sizeBytes: file.sizeBytes, path: file.path),
      );
    } finally {
      busySlots.remove(slotId);
    }
  }

  Future<void> remove(String slotId) async {
    busySlots.add(slotId);
    try {
      await _repository.removeDocument(slotId);
      documents.remove(slotId);
    } finally {
      busySlots.remove(slotId);
    }
  }

  @override
  Future<void> save() async {}
}
