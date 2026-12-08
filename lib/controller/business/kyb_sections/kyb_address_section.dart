import 'package:get/get.dart';
import 'package:zolan/controller/business/kyb_sections/kyb_section.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';
import 'package:zolan/model/business/business_address.dart';
import 'package:zolan/model/business/business_document.dart';

class KybAddressSection implements KybSection {
  KybAddressSection(this._repository);

  static const BusinessAddress _empty = BusinessAddress(
    street: '',
    city: '',
    state: '',
    country: '',
    postalCode: '',
    proofType: '',
  );

  final BusinessRepository _repository;

  final Rx<BusinessAddress> address = _empty.obs;

  void hydrate(BusinessAddress? value) => address.value = value ?? _empty;

  void change(BusinessAddress value) => address.value = value;

  void changeProofType(String proofType) {
    if (proofType == address.value.proofType) return;
    address.value = address.value.copyWith(proofType: proofType, clearProof: true);
  }

  void attachProof(KycUpload file) {
    address.value = address.value.copyWith(
      proof: BusinessDocument(
        slotId: address.value.proofType,
        fileName: file.name,
        sizeBytes: file.sizeBytes,
        path: file.path,
      ),
    );
  }

  void removeProof() => address.value = address.value.copyWith(clearProof: true);

  @override
  bool get canContinue {
    final value = address.value;
    return value.street.trim().isNotEmpty &&
        value.city.trim().isNotEmpty &&
        value.state.isNotEmpty &&
        value.country.isNotEmpty &&
        value.postalCode.trim().isNotEmpty &&
        value.proofType.isNotEmpty &&
        value.proof != null;
  }

  @override
  Future<void> save() async {
    address.value = await _repository.saveAddress(address.value);
  }
}
