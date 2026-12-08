import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/address_fields.dart';
import 'package:zolan/model/business/business_address.dart';
import 'package:zolan/model/business/business_document.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/business/business_profile.dart';
import 'package:zolan/model/business/kyb_state.dart';
import 'package:zolan/model/kyc/kyc_upload.dart';

class BusinessAccountController extends GetxController with ZlNotices {
  BusinessAccountController(this._repository, this._session);

  final BusinessRepository _repository;
  final SessionController _session;

  final Rxn<BusinessProfile> profile = Rxn<BusinessProfile>();
  final Rxn<BusinessAddress> address = Rxn<BusinessAddress>();
  final Rxn<KybState> kyb = Rxn<KybState>();
  final Rxn<BusinessOptions> options = Rxn<BusinessOptions>();

  String get industryLabel {
    final loaded = options.value;
    return loaded == null ? '' : BusinessOptions.labelOf(loaded.industries, profile.value?.industryId);
  }

  AddressFields? get addressFields {
    final current = address.value;
    if (current == null) return null;
    final proof = current.proof;
    return AddressFields.fromStreetLine(
      streetLine: current.street,
      city: current.city,
      state: current.state,
      postalCode: current.postalCode,
      bill: proof == null ? null : KycUpload(name: proof.fileName, sizeBytes: proof.sizeBytes, path: proof.path),
    );
  }

  Future<void> load() async {
    try {
      final results = await Future.wait<Object?>([
        _repository.getProfile(),
        _repository.getAddress(),
        _repository.getKyb(),
        _repository.getOptions(),
      ]);
      profile.value = results[0] as BusinessProfile;
      address.value = results[1] as BusinessAddress?;
      kyb.value = results[2] as KybState;
      options.value = results[3] as BusinessOptions;
    } on ZlApiException catch (error) {
      notifyFailure(error);
    }
  }

  Future<bool> saveIndustry(String industryId) async {
    try {
      profile.value = await _repository.updateIndustry(industryId);
      return true;
    } on ZlApiException catch (error) {
      notifyFailure(error);
      return false;
    }
  }

  Future<bool> saveAddress(AddressFields fields) async {
    final bill = fields.bill;
    final current = address.value;
    final proofTypes = options.value?.proofOfAddressTypes ?? const <BusinessOption>[];
    final proofType = current?.proofType ?? (proofTypes.isEmpty ? '' : proofTypes.first.id);
    try {
      address.value = await _repository.saveAddress(
        BusinessAddress(
          street: fields.streetLine,
          city: fields.city,
          state: fields.state,
          country: current?.country ?? _session.user.value?.country ?? '',
          postalCode: fields.postalCode,
          proofType: proofType,
          proof: bill == null
              ? null
              : BusinessDocument(slotId: proofType, fileName: bill.name, sizeBytes: bill.sizeBytes, path: bill.path),
        ),
      );
      return true;
    } on ZlApiException catch (error) {
      notifyFailure(error);
      return false;
    }
  }
}
