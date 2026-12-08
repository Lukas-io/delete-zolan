import 'package:zolan/core/security/zl_session_hub.dart';

abstract final class SessionCopy {
  static const String endedExpired = 'Your session has expired. Log in again.';
  static const String endedRevoked = 'You were signed out because your session was ended.';
  static const String endedOtherDevice = 'You were signed out because your account was opened on another device.';
  static const String endedSuspended = 'Your account is suspended. Contact support.';
  static const String endedPinLocked = 'Too many incorrect PIN attempts. You were signed out to protect your account.';
  static const String endedDeviceRevoked = 'This device was removed from your account. Log in again.';

  static const String businessDetailsIncomplete = 'Complete your business details to continue.';

  static const String pinIncorrect = 'Your PIN is incorrect.';
  static const String pinLocked = 'Too many incorrect PIN attempts. You were signed out to protect your account.';

  static const String deletePinTitle = 'Enter your PIN';
  static const String deletePinBody = 'Confirm your PIN to permanently delete your account. This cannot be undone.';

  static String? endedMessage(ZlSessionEndReason reason) => switch (reason) {
    ZlSessionEndReason.expired => endedExpired,
    ZlSessionEndReason.revoked => endedRevoked,
    ZlSessionEndReason.otherDevice => endedOtherDevice,
    ZlSessionEndReason.suspended => endedSuspended,
    ZlSessionEndReason.pinLocked => endedPinLocked,
    ZlSessionEndReason.deviceRevoked => endedDeviceRevoked,
    ZlSessionEndReason.loggedOut || ZlSessionEndReason.deleted || ZlSessionEndReason.passwordRequired => null,
  };
}
