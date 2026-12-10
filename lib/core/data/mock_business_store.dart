import 'package:zolan/core/data/mock_business_catalog.dart';
import 'package:zolan/core/data/mock_config.dart';
import 'package:zolan/model/business/business_address.dart';
import 'package:zolan/model/business/business_document.dart';
import 'package:zolan/model/business/business_owner.dart';
import 'package:zolan/model/business/business_profile.dart';
import 'package:zolan/model/business/kyb_state.dart';
import 'package:zolan/model/business/team_member.dart';

class MockBusinessStore {
  MockBusinessStore() {
    reset(BusinessProfile(businessName: '', email: '', phoneDialCode: MockConfig.defaultDial));
  }

  late BusinessProfile profile;
  BusinessAddress? address;
  final Map<String, BusinessDocument> documents = {};
  final List<BusinessOwner> owners = [];
  final List<TeamMember> team = [];
  KybStatus submittedStatus = KybStatus.notStarted;
  bool touched = false;
  int _sequence = 100;

  String nextId(String prefix) => '${prefix}_${_sequence++}';

  void reset(BusinessProfile seed) {
    profile = seed;
    address = null;
    documents.clear();
    owners.clear();
    team.clear();
    submittedStatus = KybStatus.notStarted;
    touched = false;
    _sequence = 100;
  }

  bool isStepDone(String step) {
    return switch (step) {
      MockBusinessCatalog.stepBusinessInfo => _isProfileComplete,
      MockBusinessCatalog.stepAddress => address != null && address!.proof != null && address!.street.isNotEmpty,
      MockBusinessCatalog.stepDocuments =>
        MockBusinessCatalog.options.documentSlots
            .where((slot) => slot.isRequired)
            .every((slot) => documents.containsKey(slot.id)),
      MockBusinessCatalog.stepOwners => owners.isNotEmpty,
      _ => false,
    };
  }

  KybState get kyb {
    final steps = [for (final id in MockBusinessCatalog.kybStepOrder) KybStep(id: id, isDone: isStepDone(id))];
    final status = submittedStatus.isOpenForEditing
        ? (touched || steps.any((step) => step.isDone) ? KybStatus.inProgress : KybStatus.notStarted)
        : submittedStatus;
    return KybState(status: status, steps: steps);
  }

  bool get _isProfileComplete {
    return profile.companyTypeId != null &&
        profile.registrationNumber.isNotEmpty &&
        profile.industryId != null &&
        profile.phone.isNotEmpty &&
        profile.annualTurnoverId != null &&
        profile.incomeSourceId != null &&
        profile.monthlyVolumeId != null &&
        profile.payoutCountId != null;
  }
}
