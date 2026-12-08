import 'package:get/get.dart';
import 'package:zolan/controller/business/kyb_sections/kyb_section.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/model/business/business_profile.dart';

class KybProfileSection implements KybSection {
  KybProfileSection(this._repository);

  final BusinessRepository _repository;

  final Rx<BusinessProfile> profile = BusinessProfile(
    businessName: '',
    email: '',
    phoneDialCode: ZlCountries.to.defaultCountry.dial,
  ).obs;

  void hydrate(BusinessProfile value) => profile.value = value;

  void change(BusinessProfile value) => profile.value = value;

  @override
  bool get canContinue {
    final value = profile.value;
    return value.companyTypeId != null &&
        value.registrationNumber.trim().isNotEmpty &&
        value.email.trim().isNotEmpty &&
        value.industryId != null &&
        value.phone.trim().isNotEmpty &&
        value.annualTurnoverId != null &&
        value.incomeSourceId != null &&
        value.monthlyVolumeId != null &&
        value.payoutCountId != null;
  }

  @override
  Future<void> save() async {
    profile.value = await _repository.saveProfile(profile.value);
  }
}
