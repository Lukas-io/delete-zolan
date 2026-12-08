abstract final class MockKycText {
  static const String kycDocumentNin = 'NIN';
  static const String kycLevelApprovedNotification = 'Verification approved';
  static const String kycCountry = 'Country';
  static const String kycCountrySheet = 'Select Country';
  static const String kycEnter = 'Enter';
  static const String kycSelect = 'Select';
  static const String kycDocumentNumberPlaceholder = 'Enter document number';
  static const String kycIdentityTitle = 'ID Verification';
  static const String kycDocumentType = 'Document type';
  static const String kycDocumentSheet = 'Document type';
  static const String kycDocumentPassport = 'Passport';
  static const String kycDocumentLicense = 'Driver License';
  static const String kycDocumentTypePlaceholder = 'Select document type';
  static const String kycNinTitle = 'Enter your NIN';
  static const String kycNinBody =
      'We need your NIN to create your account. Dial *346# on your registered number to get your NIN';
  static const String kycNinLabel = 'NIN';
  static const String kycNinPlaceholder = 'Enter your NIN';
  static const String kycPassportTitle = 'Enter your passport number';
  static const String kycPassportLabel = 'Passport number';
  static const String kycDocumentBody = 'Enter the number exactly as it appears on your document.';
  static const String kycLicenseTitle = 'Enter your driver license number';
  static const String kycLicenseLabel = 'Driver license number';
  static const String kycAddressTitle = 'Proof of Address';
  static const String kycHouseNumber = 'House Number';
  static const String kycStreetName = 'Street Name';
  static const String kycCity = 'City';
  static const String kycState = 'State';
  static const String kycPostalCode = 'Postal Code';
  static const String kycProofType = 'Proof of Address type';
  static const String kycProofSheet = 'Proof of address type';
  static const String kycProofUtilityBill = 'Utility bill';
  static const String kycProofBankStatement = 'Bank statement';
  static const String kycProofTenancy = 'Tenancy agreement';
  static const String kycProofTypePlaceholder = 'Select proof of address type';
  static const String kycProofUpload = 'Upload document';
  static const String kycEmploymentTitle = 'Personal and Employment Information';
  static const String kycEmploymentStatus = 'What is your current employment status?';
  static const String kycEmploymentStatusSheet = 'Employment Status';
  static const List<String> kycEmploymentStatuses = [
    'Employed (Full-time)',
    'Employed (Part-time)',
    'Self-employed',
    'Business owner',
    'Freelancer / Independent contractor',
    'Student',
    'Retired',
    'Unemployed',
    'Other',
  ];
  static const String kycOccupation = 'What is your current occupation?';
  static const String kycOccupationPlaceholder = 'Enter occupation';
  static const String kycEmployer = 'What is the name of your employer or business?';
  static const String kycMonthlyIncome = 'What is your estimated average monthly income?';
  static const String kycMonthlyIncomeSheet = 'Monthly Income';
  static const List<String> kycMonthlyIncomes = [
    'Below \$100',
    '\$100-\$500',
    '\$501-\$1,000',
    '\$1,001-\$5,000',
    '\$5,001-\$10,000',
    'Above \$10,000',
  ];
  static const String kycMonthlyIncomePlaceholder = 'Select monthly income';
  static const String kycFundsTitle = 'Source of Funds';
  static const String kycFundsSource = 'What is the primary source of funds you intend to use on Zolan?';
  static const String kycFundsSourceSheet = 'Source of funds';
  static const List<String> kycFundsSources = [
    'Salary / Employment income',
    'Personal business income',
    'Business proceeds',
    'Freelancing / Consulting income',
    'Investment returns',
  ];
  static const String kycFundsReceive = 'How do you typically receive these funds?';
  static const String kycFundsReceiveSheet = 'How do you receive these funds?';
  static const List<String> kycFundsReceiveMethods = [
    'Bank transfers',
    'Cash deposits',
    'International bank transfers',
    'Mobile money',
    'Investment platforms',
    'Payment from clients or customers',
    'Other (please specify)',
  ];
  static const String kycFundsOwnAccounts = 'Are the funds held in an account under your name?';
  static const String kycWealthTitle = 'Source of Wealth';
  static const String kycWealthSource = 'What is the primary source of your accumulated wealth?';
  static const String kycWealthSourceSheet = 'Primary Source of Wealth';
  static const List<String> kycWealthSources = [
    'Employment and salary earnings',
    'Business ownership',
    'Investments',
    'Real estate / Property',
    'Inheritance',
    'Family wealth',
    'Professional services / Consultancy',
    'Other (please specify)',
  ];
  static const String kycWealthYears =
      'Approximately how long have you been earning or accumulating wealth from your primary source?';
  static const String kycWealthYearsSheet = 'Years Earning from Primary Source';
  static const List<String> kycWealthYearsOptions = [
    'Less than 1 year',
    '1-3 years',
    '4-7 years',
    '8-10 years',
    'More than 10 years',
  ];
  static const String kycUseTitle = 'Purpose and expected activity';
  static const String kycUsePurpose = 'What is the primary reason you intend to use Zolan?';
  static const String kycUsePurposeSheet = 'Primary Purpose of Using Zolan';
  static const List<String> kycUsePurposes = [
    'Family support',
    'Education',
    'Medical',
    'Personal expenses',
    'Paying for goods',
    'Paying for services',
    'Business payments',
    'Investment',
    'Receiving payments from abroad',
    'Other',
  ];
  static const String kycUseCountries =
      'Which countries do you expect to send money to or receive money from through Zolan?';
  static const String kycUseVolume = 'What is your expected total monthly transaction volume on Zolan?';
  static const String kycUseVolumeSheet = 'Expected Monthly Transaction Volume';
  static const List<String> kycUseVolumes = [
    'Below \$500',
    '\$500-\$2,000',
    '\$2,001-\$5,000',
    '\$5,001-\$10,000',
    '\$10,001-\$25,000',
    'Above \$25,000',
  ];
  static const String kycUseFrequency = 'How frequently do you expect to transact on Zolan?';
  static const String kycUseFrequencySheet = 'Expected Transaction Frequency';
  static const List<String> kycUseFrequencies = ['Daily', 'Several times a week', 'Weekly', 'Monthly', 'Occasionally'];
  static const String kycRecipientTitle = 'Recipient and Transaction Information';
  static const String kycRecipientWho = 'Who will typically receive the funds you send through Zolan?';
  static const String kycRecipientWhoSheet = 'Who Do You Usually Send Funds To?';
  static const List<String> kycRecipientWhoOptions = [
    'Family members',
    'Friends',
    'Business partners',
    'Suppliers',
    'Service providers',
    'Other (please specify)',
  ];
  static const String kycRecipientForOthers = 'Will you transact for anyone other than yourself?';
  static const String kycRecipientFromOthers = 'Will you regularly receive money from other people?';
  static const String kycPepTitle = 'Politically exposed persons (PEP)';
  static const String kycPepPosition =
      'Are you currently, or have you previously been, entrusted with a prominent public position or function in Nigeria or another country?';
  static const String kycPepAssociate =
      'Are you a close family member or known close associate of someone who currently holds or previously held a prominent public position?';
  static const String kycDeclarationsTitle = 'Declarations';
  static const String kycSubmit = 'Submit';
  static const List<String> kycDeclarations = [
    'The information I have given is accurate and complete.',
    'The funds I will use come from lawful sources, belong to me or I am authorised to use them, and I know of no legal restriction on using Zolan for the purposes I declared.',
    'I agree that Zolan and its licensed partners may run identity, sanctions, PEP and other compliance checks, and I will provide more information or documents if reasonably asked.',
    'I will tell Zolan about material changes to this information',
    "I have read Zolan's Privacy Notice, including how my information and documents are processed and shared.",
  ];
}
