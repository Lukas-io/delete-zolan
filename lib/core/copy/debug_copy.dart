import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/data/zl_api_exception.dart';

abstract final class DebugCopy {
  static const String title = 'Security switches';
  static const String entryLabel = 'Open security switches';
  static const String reset = 'Reset all';
  static const String resetNote = 'Switches also reset on every launch.';

  static const String sectionSession = 'Session';
  static const String sectionDevice = 'Device';
  static const String sectionPayments = 'Payments';
  static const String sectionKyc = 'KYC';
  static const String sectionApp = 'App';
  static const String sectionScreen = 'Screen and permissions';

  static const String sessionOutcome = 'Session outcome';
  static const String persistSession = 'Persist session';
  static const String lockTimeout = 'Lock timeout';
  static const String pinLockAfter = 'PIN lock after wrong attempts';
  static const String deviceIntegrity = 'Device integrity';
  static const String isNewDevice = 'New device';
  static const String sendOutcome = 'Send outcome';
  static const String kycReview = 'KYC review result';
  static const String kycSubmitFails = 'KYC submit fails';
  static const String payeeName = 'Payee name';
  static const String disabledChannels = 'Disabled channels';
  static const String forceUpdate = 'Force update';
  static const String maintenance = 'Maintenance';
  static const String biometrics = 'Biometrics';
  static const String forceCaptured = 'Force screen capture';
  static const String permissionsUnavailable = 'Permissions unavailable';
  static const String mismatchedAddress = 'Mismatched deposit address';
  static const String convertDisabled = 'Convert switched off';
  static const String usdAccountComingSoon = 'USD account coming soon';
  static const String simulateDeposit = 'Simulate NGN deposit';
  static const String configNotice = 'Server notice';
  static const String twoFactorInvalidCode = 'Two-factor code invalid';
  static const String sectionBusiness = 'Business';
  static const String kybSubmitFails = 'Business verification submit fails';
  static const String kybAutoVerify = 'Verify business after review delay';
  static const String verifyBusinessNow = 'Verify business now';
  static const String teamAddFails = 'Add team member fails';
  static const String teamEmpty = 'Team is empty';
  static const String integrityResponse = 'Integrity response (set in code)';
  static const String deniedActions = 'Denied actions';
  static const String allowed = 'Allowed';

  static const String seconds5 = '5 s';
  static const String seconds60 = '60 s';
  static const String attempts2 = '2';
  static const String attempts5 = '5';

  static const String sessionExpired = 'Your session has expired. Log in again.';
  static const String sessionRevoked = 'You were signed out because your account was used on another device.';
  static const String accountSuspended = 'Your account is suspended. Contact support.';
  static const String maintenanceMessage = 'Zolan is down for maintenance. Try again shortly.';
  static const String upgradeRequired = 'Update the app to continue.';

  static String messageFor(ZlErrorCode code) => switch (code) {
    ZlErrorCode.sessionExpired => sessionExpired,
    ZlErrorCode.sessionRevoked => sessionRevoked,
    ZlErrorCode.accountSuspended => accountSuspended,
    ZlErrorCode.maintenance => maintenanceMessage,
    ZlErrorCode.upgradeRequired => upgradeRequired,
    _ => Copy.somethingWentWrong,
  };

  static String label(Enum value) => switch (value.name) {
    'ok' => 'OK',
    'expireNext' => 'Expire next',
    'revokeNext' => 'Revoke next',
    'suspendNext' => 'Suspend next',
    'clean' => 'Clean',
    'suspicious' => 'Suspicious',
    'compromised' => 'Compromised',
    'tampered' => 'Tampered',
    'approve' => 'Approve',
    'reject' => 'Reject',
    'fail' => 'Fail',
    'timeoutAfterCommit' => 'Timeout after commit',
    'rateLimited' => 'Rate limited',
    'limitExceeded' => 'Limit exceeded',
    'stepUpRequired' => 'Step-up required',
    'match' => 'Match',
    'mismatch' => 'Mismatch',
    'unresolved' => 'Unresolved',
    'available' => 'Available',
    'unavailable' => 'Unavailable',
    'changed' => 'Changed',
    'send' => 'Send',
    'convert' => 'Convert',
    'addMoney' => 'Add money',
    'createAccount' => 'Create account',
    'addBeneficiary' => 'Add beneficiary',
    'exportStatement' => 'Export statement',
    'withdrawCrypto' => 'Withdraw crypto',
    'kycTierRequired' => 'KYC tier required',
    'channelDisabled' => 'Channel disabled',
    'deviceRestricted' => 'Device restricted',
    'upgradeRequired' => 'Upgrade required',
    _ => value.name,
  };
}
