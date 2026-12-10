import 'package:zolan/model/auth/business_signup.dart';
import 'package:zolan/model/business/business_option.dart';
import 'package:zolan/model/business/kyb_state.dart';
import 'package:zolan/model/business/team_member.dart';

abstract final class MockBusinessCatalog {
  static const String stepBusinessInfo = KybStepIds.businessInfo;
  static const String stepAddress = KybStepIds.address;
  static const String stepDocuments = KybStepIds.documents;
  static const String stepOwners = KybStepIds.owners;

  static const List<String> kybStepOrder = [stepBusinessInfo, stepAddress, stepDocuments, stepOwners];

  static const String roleOwner = 'owner';
  static const String roleAdmin = 'admin';
  static const String roleManager = 'manager';
  static const String roleMember = 'member';
  static const String roleViewer = 'viewer';

  static List<BusinessOption> _of(List<String> labels) => [
    for (final label in labels) BusinessOption(id: _slug(label), label: label),
  ];

  static String _slug(String label) =>
      label.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_|_$'), '');

  static final BusinessSignupOptions signupOptions = BusinessSignupOptions(
    interests: _of(const [
      'Receive global payments',
      'Send money internationally',
      'Hold multiple currencies',
      'Send or receive stablecoins',
    ]),
    referralSources: _of(const [
      'A business referral',
      'Online search',
      'Social media',
      'Others (Chatbots - ChatGPT, Claude, Meta AI, etc)',
    ]),
  );

  static final BusinessOptions options = BusinessOptions(
    companyTypes: _of(const [
      'Sole Proprietorship',
      'Partnership',
      'Limited Liability Partnership (LLP)',
      'Private Limited Company (Ltd)',
      'Public Limited Company',
      'Company Limited by Guarantee / Non-profit Company',
      'Trust, NGO or Association Cooperative',
      'Other (please specify)',
    ]),
    industries: _of(const [
      'Agriculture & Agro-processing',
      'Automotive & Auto Parts',
      'Beauty, Cosmetics & Hair',
      'Betting & Gambling',
      'Building Materials & Construction',
      'Charity, NGO & Non-profit',
      'Consulting & Professional Services',
      'Crypto & Digital Assets',
      'E-commerce & Online Retail',
      'Education & Education Services',
      'Electronics & Gadgets',
      'Entertainment, Media & Events',
      'Fashion, Textiles & Apparel',
      'FMCG & Consumer Goods',
      'Food & Beverages',
      'Furniture & Home Décor',
      'Gaming & Esports',
      'General Trading & Import/Export',
      'Healthcare & Medical Equipment',
      'Hospitality & Travel',
      'Jewellery, Gold & Precious Metals',
      'Legal Services',
      'Logistics, Freight & Clearing',
      'Manufacturing',
      'Marketing & Advertising',
      'Money Transfer / Payment Services',
      'Oil & Gas',
      'Packaging & Plastics',
      'Pharmaceuticals',
      'Real Estate',
      'Religious Organisation',
      'Security & Defence Equipment',
      'Software & Technology',
      'Sourcing & Procurement Agent',
      'Telecommunications',
      'Toys, Baby & Kids Products',
      'Others',
    ]),
    annualTurnovers: _of(const [
      'Under \$50,000',
      '\$50,000 - \$250,000',
      '\$250,001 - \$1,000,000',
      '\$1,000,001 - \$5,000,000',
      '\$5,000,001 - \$20,000,000',
      'Above \$20,000,000',
    ]),
    incomeSources: _of(const [
      'Business revenue / Sales',
      'Shareholder or owner capital',
      'Loans or credit facilities',
      'Investment or funding raised',
      'Grants or donations',
      'Sale of assets',
      'Funds received from customers for onward payment',
      'Other (please specify)',
    ]),
    monthlyVolumes: _of(const [
      'Under \$5,000',
      '\$5,000 - \$20,000',
      '\$20,001 - \$50,000',
      '\$50,001 - \$100,000',
      '\$100,001 - \$250,000',
      '\$250,001 - \$500,000',
      '\$500,001 - \$1,000,000',
      'Above \$1,000,000',
    ]),
    payoutCounts: _of(const ['1 - 10', '11 - 50', '51 - 200', '201 - 1,000', 'Above 1,000']),
    states: _of(const [
      'Abia',
      'Adamawa',
      'Akwa Ibom',
      'Anambra',
      'Bauchi',
      'Bayelsa',
      'Benue',
      'Borno',
      'Cross River',
      'Delta',
      'Ebonyi',
      'Edo',
      'Ekiti',
      'Enugu',
      'Federal Capital Territory',
      'Gombe',
      'Imo',
      'Jigawa',
      'Kaduna',
      'Kano',
      'Katsina',
      'Kebbi',
      'Kogi',
      'Kwara',
      'Lagos',
      'Nasarawa',
      'Niger',
      'Ogun',
      'Ondo',
      'Osun',
      'Oyo',
      'Plateau',
      'Rivers',
      'Sokoto',
      'Taraba',
      'Yobe',
      'Zamfara',
    ]),
    proofOfAddressTypes: _of(const ['Utility bill', 'Bank Statement']),
    idDocumentTypes: _of(const ['Passport', 'National ID']),
    genders: _of(const ['Male', 'Female', 'Others']),
    // TODO(api): GAPS S75 owner age and ownership rules are not served
    ownerRules: const OwnerRules(minAgeYears: 18, maxAgeYears: 100, minOwnershipPercent: 25, maxOwnershipPercent: 100),
    documentSlots: const [
      BusinessDocumentSlot(id: 'cac', label: 'CAC', isRequired: true),
      BusinessDocumentSlot(id: 'memart', label: 'Memorandum and Articles of Association', isRequired: true),
      BusinessDocumentSlot(id: 'operating_license', label: 'Operating License (Optional)', isRequired: false),
      BusinessDocumentSlot(id: 'board_resolution', label: 'Board Resolution (Optional)', isRequired: false),
    ],
  );

  static const TeamPermission _viewBalance = TeamPermission(id: 'view_balance', label: 'View account balance');
  static const TeamPermission _viewTransactions = TeamPermission(id: 'view_transactions', label: 'View transactions');
  static const TeamPermission _initiateTransfers = TeamPermission(
    id: 'initiate_transfers',
    label: 'Initiate transfers',
  );
  static const TeamPermission _approveTransfers = TeamPermission(id: 'approve_transfers', label: 'Approve transfers');
  static const TeamPermission _completePayments = TeamPermission(id: 'complete_payments', label: 'Complete payments');
  static const TeamPermission _addRecipients = TeamPermission(id: 'add_recipients', label: 'Add recipients');
  static const TeamPermission _manageTeam = TeamPermission(id: 'manage_team', label: 'Manage team members');
  static const TeamPermission _inviteMembers = TeamPermission(id: 'invite_members', label: 'Invite members');
  static const TeamPermission _assignRoles = TeamPermission(id: 'assign_roles', label: 'Assign roles');
  static const TeamPermission _viewStatements = TeamPermission(id: 'view_statements', label: 'View statements');
  static const TeamPermission _deleteTeam = TeamPermission(id: 'delete_team', label: 'Delete team');

  static const List<TeamPermission> _adminPermissions = [
    _viewBalance,
    _viewTransactions,
    _initiateTransfers,
    _approveTransfers,
    _completePayments,
    _addRecipients,
    _manageTeam,
    _inviteMembers,
    _assignRoles,
    _viewStatements,
  ];

  static const List<TeamRole> roles = [
    TeamRole(id: roleOwner, label: 'Owner', permissions: [..._adminPermissions, _deleteTeam]),
    TeamRole(id: roleAdmin, label: 'Admin', permissions: _adminPermissions),
    TeamRole(
      id: roleManager,
      label: 'Manager',
      permissions: [
        _viewBalance,
        _viewTransactions,
        _initiateTransfers,
        _approveTransfers,
        _completePayments,
        _addRecipients,
        _inviteMembers,
        _viewStatements,
      ],
    ),
    TeamRole(
      id: roleMember,
      label: 'Member',
      permissions: [_viewBalance, _viewTransactions, _initiateTransfers, _addRecipients, _viewStatements],
    ),
    TeamRole(id: roleViewer, label: 'Viewer', permissions: [_viewBalance, _viewTransactions, _viewStatements]),
  ];
}
