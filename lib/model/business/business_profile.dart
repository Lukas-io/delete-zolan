class BusinessProfile {
  const BusinessProfile({
    required this.businessName,
    required this.email,
    required this.phoneDialCode,
    this.phone = '',
    this.companyTypeId,
    this.registrationNumber = '',
    this.tradingName = '',
    this.description = '',
    this.taxId = '',
    this.industryId,
    this.annualTurnoverId,
    this.incomeSourceId,
    this.monthlyVolumeId,
    this.payoutCountId,
    this.website = '',
    this.primaryInterestId,
    this.referralSourceId,
  });

  final String businessName;
  final String email;
  final String phoneDialCode;
  final String phone;
  final String? companyTypeId;
  final String registrationNumber;
  final String tradingName;
  final String description;
  final String taxId;
  final String? industryId;
  final String? annualTurnoverId;
  final String? incomeSourceId;
  final String? monthlyVolumeId;
  final String? payoutCountId;
  final String website;
  final String? primaryInterestId;
  final String? referralSourceId;

  String get fullPhone => phone.isEmpty ? '' : '$phoneDialCode$phone';

  BusinessProfile copyWith({
    String? businessName,
    String? email,
    String? phoneDialCode,
    String? phone,
    String? companyTypeId,
    String? registrationNumber,
    String? tradingName,
    String? description,
    String? taxId,
    String? industryId,
    String? annualTurnoverId,
    String? incomeSourceId,
    String? monthlyVolumeId,
    String? payoutCountId,
    String? website,
    String? primaryInterestId,
    String? referralSourceId,
  }) {
    return BusinessProfile(
      businessName: businessName ?? this.businessName,
      email: email ?? this.email,
      phoneDialCode: phoneDialCode ?? this.phoneDialCode,
      phone: phone ?? this.phone,
      companyTypeId: companyTypeId ?? this.companyTypeId,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      tradingName: tradingName ?? this.tradingName,
      description: description ?? this.description,
      taxId: taxId ?? this.taxId,
      industryId: industryId ?? this.industryId,
      annualTurnoverId: annualTurnoverId ?? this.annualTurnoverId,
      incomeSourceId: incomeSourceId ?? this.incomeSourceId,
      monthlyVolumeId: monthlyVolumeId ?? this.monthlyVolumeId,
      payoutCountId: payoutCountId ?? this.payoutCountId,
      website: website ?? this.website,
      primaryInterestId: primaryInterestId ?? this.primaryInterestId,
      referralSourceId: referralSourceId ?? this.referralSourceId,
    );
  }
}
