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
