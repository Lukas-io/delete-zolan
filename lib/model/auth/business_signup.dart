import 'package:zolan/model/business/business_option.dart';

class BusinessSignupDetails {
  const BusinessSignupDetails({
    required this.businessName,
    required this.middleName,
    required this.primaryInterestId,
    required this.referralSourceId,
  });

  final String businessName;
  final String middleName;
  final String primaryInterestId;
  final String referralSourceId;
}

class BusinessSignupOptions {
  const BusinessSignupOptions({required this.interests, required this.referralSources});

  final List<BusinessOption> interests;
  final List<BusinessOption> referralSources;
}
