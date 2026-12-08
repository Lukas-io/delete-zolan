abstract final class AccountRoutes {
  static const String account = '/account';
  static const String personalDetails = '/account/personal';
  static const String businessDetails = '/account/business';
  static const String editIndustry = '/account/business/industry';
  static const String editAddress = '/account/personal/address';
  static const String editNextOfKin = '/account/personal/next-of-kin';
  static const String bankAccounts = '/account/bank-accounts';
  static const String beneficiaries = '/account/beneficiaries';
  static const String verification = '/account/verification';
  static const String security = '/account/security';
  static const String changePassword = '/account/security/password';
  static const String changePin = '/account/security/pin';
  static const String twoFactor = '/account/security/two-factor';
  static const String twoFactorScan = '/account/security/two-factor/scan';
  static const String twoFactorCode = '/account/security/two-factor/code';
  static const String twoFactorDone = '/account/security/two-factor/done';
  static const String devices = '/account/security/devices';
  static const String notificationSettings = '/account/notification-settings';
  static const String activity = '/account/activity';
  static const String statement = '/account/activity/statement';
  static const String transactions = '/account/activity/transactions';
  static const String support = '/account/support';
  static const String terms = '/account/terms';
  static const String privacy = '/account/privacy';
  static const String deleteAccount = '/account/delete';
}
