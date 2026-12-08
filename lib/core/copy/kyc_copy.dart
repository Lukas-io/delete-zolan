abstract final class KycCopy {
  static const String select = 'Select';
  static const String enter = 'Enter';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String continueLabel = 'Continue';
  static const String submit = 'Submit';
  static const String tryAgain = 'Try again';

  static const String sheetTitle = 'Complete your KYC Verification';
  static const String sheetBody = 'Verify your details to unlock more features and higher transaction limits.';
  static const String identityTitle = 'ID Verification';
  static const String identityBody = 'Verify your identity with a valid ID.';
  static const String addressTitle = 'Proof of Address';
  static const String addressBody = 'Confirm your residential address with a supporting document.';
  static const String dueDiligenceTitle = 'Enhanced Due Diligence';
  static const String dueDiligenceBody = 'Provide additional information for enhanced verification.';

  static const String statusApproved = 'Verified';
  static const String statusInReview = 'Under review';
  static const String statusNotVerified = 'Not verified';
  static const String statusRejected = 'Rejected';
  static const String statusLocked = 'Locked';
  static const String rejectedBody = 'We could not verify these details.';
  static const String lockedBody = 'Complete the previous level first.';

  static const String cardTitle = 'Complete your KYC';
  static const String cardTitleBusiness = 'Complete your KYB';
  static const String cardBody = 'Verify your identity to unlock secure payments.';
  static const String cardAction = 'Verify';
  static const String cardPendingTitle = 'Pending review';
  static const String reviewBody = 'We will let you know once your details are reviewed';
  static const String cardFailedTitle = 'Verification failed';
  static const String cardFailedBody = 'We could not verify your details. Try again.';
  static const String submittedTitle = 'Details submitted';
  static const String levelApprovedNotification = 'Verification approved';

  static const String country = 'Country';
  static const String documentType = 'Document type';
  static const String documentTypePlaceholder = 'Select document type';
  static const String documentSheet = 'Document type';
  static const String documentPassport = 'Passport';
  static const String documentLicense = 'Driver License';
  static const String documentNin = 'NIN';
  static const String ninTitle = 'Enter your NIN';
  static const String ninBody = 'We need your NIN to create your account. Dial *346# on your registered number to get your NIN';
  static const String ninLabel = 'NIN';
  static const String ninPlaceholder = 'Enter your NIN';
  static const String passportTitle = 'Enter your passport number';
  static const String passportLabel = 'Passport number';
  static const String licenseTitle = 'Enter your driver license number';
  static const String licenseLabel = 'Driver license number';
  static const String documentBody = 'Enter the number exactly as it appears on your document.';
  static const String documentNumberPlaceholder = 'Enter document number';

  static const String houseNumber = 'House Number';
  static const String streetName = 'Street Name';
  static const String city = 'City';
  static const String state = 'State';
  static const String postalCode = 'Postal Code';
  static const String proofType = 'Proof of Address type';
  static const String proofTypePlaceholder = 'Select proof of address type';
  static const String proofSheet = 'Proof of address type';
  static const String proofUtilityBill = 'Utility bill';
  static const String proofBankStatement = 'Bank statement';
  static const String proofTenancy = 'Tenancy agreement';
  static const String proofUpload = 'Upload document';
  static const String uploadFile = 'Upload file';
  static const String uploadFormats = 'PDF, JPEG, or PNG';
  static const String uploadFailed = 'We could not read that file. Try another.';
  static const String removeFile = 'Remove file';

  static const String employmentTitle = 'Personal and Employment Information';
  static const String employmentStatus = 'What is your current employment status?';
  static const String employmentStatusSheet = 'Employment Status';
  static const String occupation = 'What is your current occupation?';
  static const String occupationPlaceholder = 'Enter occupation';
  static const String employer = 'What is the name of your employer or business?';
  static const String countrySheet = 'Select Country';
  static const String monthlyIncome = 'What is your estimated average monthly income?';
  static const String monthlyIncomePlaceholder = 'Select monthly income';
  static const String monthlyIncomeSheet = 'Monthly Income';

  static const String fundsTitle = 'Source of Funds';
  static const String fundsSource = 'What is the primary source of funds you intend to use on Zolan?';
  static const String fundsSourceSheet = 'Source of funds';
  static const String fundsReceive = 'How do you typically receive these funds?';
  static const String fundsReceiveSheet = 'How do you receive these funds?';
  static const String fundsOwnAccounts = 'Are the funds held in an account under your name?';

  static const String wealthTitle = 'Source of Wealth';
  static const String wealthSource = 'What is the primary source of your accumulated wealth?';
  static const String wealthSourceSheet = 'Primary Source of Wealth';
  static const String wealthYears =
      'Approximately how long have you been earning or accumulating wealth from your primary source?';
  static const String wealthYearsSheet = 'Years Earning from Primary Source';

  static const String useTitle = 'Purpose and expected activity';
  static const String usePurpose = 'What is the primary reason you intend to use Zolan?';
  static const String usePurposeSheet = 'Primary Purpose of Using Zolan';
  static const String useCountries =
      'Which countries do you expect to send money to or receive money from through Zolan?';
  static const String useVolume = 'What is your expected total monthly transaction volume on Zolan?';
  static const String useVolumeSheet = 'Expected Monthly Transaction Volume';
  static const String useFrequency = 'How frequently do you expect to transact on Zolan?';
  static const String useFrequencySheet = 'Expected Transaction Frequency';

  static const String recipientTitle = 'Recipient and Transaction Information';
  static const String recipientWho = 'Who will typically receive the funds you send through Zolan?';
  static const String recipientWhoSheet = 'Who Do You Usually Send Funds To?';
  static const String recipientForOthers = 'Will you transact for anyone other than yourself?';
  static const String recipientFromOthers = 'Will you regularly receive money from other people?';

  static const String pepTitle = 'Politically exposed persons (PEP)';
  static const String pepPosition =
      'Are you currently, or have you previously been, entrusted with a prominent public position or function in Nigeria or another country?';
  static const String pepAssociate =
      'Are you a close family member or known close associate of someone who currently holds or previously held a prominent public position?';

  static const String declarationsTitle = 'Declarations';
  static const List<String> declarations = [
    'The information I have given is accurate and complete.',
    'The funds I will use come from lawful sources, belong to me or I am authorised to use them, and I know of no legal restriction on using Zolan for the purposes I declared.',
    'I agree that Zolan and its licensed partners may run identity, sanctions, PEP and other compliance checks, and I will provide more information or documents if reasonably asked.',
    'I will tell Zolan about material changes to this information',
    "I have read Zolan's Privacy Notice, including how my information and documents are processed and shared.",
  ];

  static const List<String> employmentStatuses = [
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
  static const List<String> monthlyIncomes = [
    'Below \$100',
    '\$100-\$500',
    '\$501-\$1,000',
    '\$1,001-\$5,000',
    '\$5,001-\$10,000',
    'Above \$10,000',
  ];
  static const List<String> fundsSources = [
    'Salary / Employment income',
    'Personal business income',
    'Business proceeds',
    'Freelancing / Consulting income',
    'Investment returns',
  ];
  static const List<String> fundsReceiveMethods = [
    'Bank transfers',
    'Cash deposits',
    'International bank transfers',
    'Mobile money',
    'Investment platforms',
    'Payment from clients or customers',
    'Other (please specify)',
  ];
  static const List<String> wealthSources = [
    'Employment and salary earnings',
    'Business ownership',
    'Investments',
    'Real estate / Property',
    'Inheritance',
    'Family wealth',
    'Professional services / Consultancy',
    'Other (please specify)',
  ];
  static const List<String> wealthYearsOptions = [
    'Less than 1 year',
    '1-3 years',
    '4-7 years',
    '8-10 years',
    'More than 10 years',
  ];
  static const List<String> usePurposes = [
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
  static const List<String> recipientWhoOptions = [
    'Family members',
    'Friends',
    'Business partners',
    'Suppliers',
    'Service providers',
    'Other (please specify)',
  ];
  static const List<String> useVolumes = [
    'Below \$500',
    '\$500-\$2,000',
    '\$2,001-\$5,000',
    '\$5,001-\$10,000',
    '\$10,001-\$25,000',
    'Above \$25,000',
  ];
  static const List<String> useFrequencies = ['Daily', 'Several times a week', 'Weekly', 'Monthly', 'Occasionally'];
}
