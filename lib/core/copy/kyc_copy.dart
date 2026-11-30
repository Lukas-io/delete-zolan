abstract final class KycCopy {
  static const String select = 'Select';
  static const String enter = 'Enter';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String continueLabel = 'Continue';
  static const String back = 'Back';

  static const String employmentTitle = 'Personal and Employment Information';
  static const String employmentStatus = 'What is your current employment status?';
  static const String employmentStatusSheet = 'Employment Status';
  static const String occupation = 'What is your current occupation?';
  static const String occupationPlaceholder = 'Enter occupation';
  static const String employer = 'What is the name of your employer or business?';
  static const String jobTitle = 'What is your job title or primary business activity?';
  static const String jobTitlePlaceholder = 'Job title';
  static const String residence = 'What country do you currently reside in?';
  static const String residencePlaceholder = 'Select country';
  static const String nationalitySheet = 'Nationality';
  static const String monthlyIncome = 'What is your estimated average monthly income?';
  static const String monthlyIncomePlaceholder = 'Select monthly income';
  static const String monthlyIncomeSheet = 'Monthly Income';

  static const String fundsTitle = 'Source of Funds';
  static const String fundsSource = 'What is the primary source of funds you intend to use on Zolan?';
  static const String fundsSourceSheet = 'Source of funds';
  static const String fundsReceive = 'How do you typically receive these funds?';
  static const String fundsReceiveSheet = 'How do you receive these funds?';
  static const String fundsOwnAccounts =
      'Will the funds you intend to transact with on Zolan come from bank accounts or financial accounts held in your name?';
  static const String fundsCanProve =
      'Can you provide supporting documentation to verify your source of funds if requested?';
  static const String fundsDocuments = 'Which documents can you provide to support your source of funds?';
  static const String fundsDocumentsSheet = 'Source of Funds Documents';

  static const String wealthTitle = 'Source of Wealth';
  static const String wealthSource = 'What is the primary source of your accumulated wealth?';
  static const String wealthSourceSheet = 'Primary Source of Wealth';
  static const String wealthYears =
      'Approximately how long have you been earning or accumulating wealth from your primary source?';
  static const String wealthYearsSheet = 'Years Earning from Primary Source';

  static const String useTitle = 'Intended Use of Zolan';
  static const String usePurpose = 'What is the primary reason you intend to use Zolan?';
  static const String usePurposeSheet = 'Primary Purpose of Using Zolan';
  static const String useCountries =
      'Which countries do you expect to send money to or receive money from through Zolan?';
  static const String useVolume = 'What is your expected total monthly transaction volume on Zolan?';
  static const String useVolumeSheet = 'Expected Monthly Transaction Volume';
  static const String useAverage = 'What is the average amount you expect to transact per transaction?';
  static const String useAverageSheet = 'Average Transaction Amount';
  static const String useFrequency = 'How frequently do you expect to transact on Zolan?';
  static const String useFrequencySheet = 'Expected Transaction Frequency';
  static const String useFor =
      'Will you be making transactions on Zolan solely for yourself or on behalf of another person?';
  static const String useForSheet = 'Who Are You Transacting For?';

  static const String recipientTitle = 'Recipient and Transaction Information';
  static const String recipientWho = 'Who will typically receive the funds you send through Zolan?';
  static const String recipientWhoSheet = 'Who Do You Usually Send Funds To?';
  static const String recipientRelationship =
      'What is your relationship with the individuals or entities receiving your transfers?';
  static const String recipientPurpose = 'What is the primary purpose of your transfers?';
  static const String recipientPurposeSheet = 'Primary Transfer Purpose';
  static const String recipientThirdParty =
      'Do you expect to regularly receive funds from third parties through Zolan?';

  static const String pepTitle = 'Politically Exposed Person Declaration';
  static const String pepPosition =
      'Are you currently, or have you previously been, entrusted with a prominent public position or function in Nigeria or another country?';
  static const String pepAssociate =
      'Are you a close family member or known close associate of someone who currently holds or previously held a prominent public position?';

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
  // TODO(design): N76 the Nationality sheet draws business types instead of countries, this list is a stand in
  static const List<String> countries = [
    'Nigeria',
    'Ghana',
    'Kenya',
    'South Africa',
    'United States',
    'United Kingdom',
    'China',
    'India',
    'Hong Kong',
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
  static const List<String> fundsDocumentsOptions = [
    'Recent personal bank statements',
    'Payslips',
    'Employment letter',
    'Tax returns',
    'Business registration documents',
    'Business bank statements',
    'Investment statements',
    'Client contracts or invoices',
    'Other supporting documentation',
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
    'Sending money to family and friends abroad',
    'Sending money to suppliers or business partners',
    'Paying for goods or services internationally',
    'Receiving money from abroad',
    'Making personal international transfers',
    'Sending money across African countries',
    'Receiving money across African countries',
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
  static const List<String> useAverages = [
    'Below \$100',
    '\$100-\$500',
    '\$501-\$1,000',
    '\$1,001-\$5,000',
    '\$5,001-\$10,000',
    'Above \$10,000',
  ];
  static const List<String> useFrequencies = ['Daily', 'Several times a week', 'Weekly', 'Monthly', 'Occasionally'];
  static const List<String> useForOptions = [
    'Solely for myself',
    'On behalf of family members',
    'On behalf of friends',
    'On behalf of another individual',
    'A combination of the above',
  ];
  static const List<String> recipientWhoOptions = [
    'Family members',
    'Friends',
    'Business partners',
    'Suppliers',
    'Service providers',
    'Other (please specify)',
  ];
  static const List<String> transferPurposes = [
    'Family support',
    'Education expenses',
    'Medical expenses',
    'Personal maintenance',
    'Purchase of goods',
    'Payment for services',
    'Business-related payments',
    'Investment',
    'Other (please specify)',
  ];
}
