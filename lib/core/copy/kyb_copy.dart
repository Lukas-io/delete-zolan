abstract final class KybCopy {
  static const String verificationTitle = 'Account verification';
  static const String statusVerified = 'Verified';
  static const String statusUnderReview = 'Under review';

  static const String businessInfoRowTitle = 'Business information';
  static const String businessInfoRowBody = 'Provide your business details';
  static const String addressRowTitle = 'Business Address';
  static const String addressRowBody = 'Enter your registered business address.';
  static const String documentsRowTitle = 'Business Document';
  static const String documentsRowBody = 'Upload your business documents.';
  static const String ownersRowTitle = 'Team';
  static const String ownersRowBody = 'Add team members to manage payment';

  static const String verifiedTitle = 'Verification completed';
  static const String verifiedBody =
      'Your NGN bank account has been created. You can now view your account details to receive money';
  static const String done = 'Done';
  static const String submitted = 'Your business is under review';

  static const String continueLabel = 'Continue';
  static const String submit = 'Submit';
  static const String addNew = 'Add new';
  static const String loadFailed = 'We could not load your business verification.';

  static const String infoTitle = 'Enter your business information';
  static const String companyType = 'Company Type';
  static const String companyTypePlaceholder = 'Select type';
  static const String registrationNumber = 'RN Number';
  static const String tradingName = 'Trading Name';
  static const String tradingNameHelper = 'The name your customers know by';
  static const String description = 'Business Description';
  static const String email = 'Business Email';
  static const String taxId = 'Tax ID';
  static const String industry = 'Industry';
  static const String industryPlaceholder = 'Select Industry';
  static const String phone = 'Business Phone Number';
  static const String phonePlaceholder = '812345678';
  static const String annualTurnover = 'Expected monthly income';
  static const String incomeSource = 'Primary source of funds';
  static const String monthlyVolume = 'Monthly transaction volume';
  static const String payoutCount = 'Expected number of payouts per month';
  static const String website = 'Business Website (Optional)';
  static const String websitePlaceholder = 'Business Website';
  static const String select = 'Select';

  static const String companyTypeSheet = 'Company Type';
  static const String industrySheet = 'Industry';
  static const String annualTurnoverSheet = 'Annual Turnover';
  static const String incomeSourceSheet = 'Primary Source of Income';
  static const String monthlyVolumeSheet = 'Monthly transaction volume';
  static const String payoutCountSheet = 'Expected number of payouts per month';

  static const String addressTitle = 'Enter your business address';
  static const String street = 'Street Address';
  static const String city = 'City';
  static const String state = 'State';
  static const String stateSheet = 'State';
  static const String country = 'Country';
  static const String countryPlaceholder = 'Select Country';
  static const String postalCode = 'Postal Code';
  static const String proofType = 'Proof of Address type';
  static const String proofTypePlaceholder = 'Select proof of address type';
  static const String proofSheet = 'Proof of Address';
  static const String proofHelper = 'Proof of Address must show your business address.';
  static String uploadProof(String type) => 'Upload $type';

  static const String documentsTitle = 'Upload business document';
  static const String uploadFile = 'Upload file';
  static const String uploadFormats = 'PDF, JPEG, or PNG';
  static const String chooseFile = 'Choose File';
  static const String takePhoto = 'Take Photo';
  static const String chooseFromLibrary = 'Choose from library';
  static const String chooseFromFile = 'Choose from file';

  static const String ownersTitle = 'Who owns or controls this business?';
  static const String ownersNotice =
      'Regulatory requirements mandate that all individuals owning 25% or more of this business must be declared.';
  static const String fullName = 'Full Name';
  static const String emailAddress = 'Email Address';
  static const String phoneNumber = 'Phone Number';
  static const String dateOfBirth = 'Date of Birth';
  static const String dateOfBirthPlaceholder = 'dd/mm/yyyy';
  static const String gender = 'Gender';
  static const String genderSheet = 'Gender';
  static const String residentialAddress = 'Residential Address';
  static const String ownership = 'Ownership %';
  static const String idDocumentType = 'ID Document Type';
  static const String idDocumentTypePlaceholder = 'Select ID Document Type';
  static const String idDocumentUpload = 'ID Document';
  static const String isDirector = 'Are you a director?';
  static const String isPoliticallyExposed = 'Are you a politically exposed person (PEP).';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String addedOwners = 'Owners and directors';
  static const String directorTag = 'Director';
  static const String ownerAdded = 'Owner saved';
  static const String ownerRemoved = 'Owner removed';
  static String ownerSummary(String percent, {required bool isDirector}) =>
      isDirector ? '$percent% · $directorTag' : '$percent%';
}
