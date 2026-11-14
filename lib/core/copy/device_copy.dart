abstract final class DeviceCopy {
  static const String title = 'Devices';
  static const String intro = 'Devices that can sign in to your account.';
  static const String thisDevice = 'This device';
  static const String platformIos = 'iPhone';
  static const String platformAndroid = 'Android';
  static const String lastSeenNow = 'Active now';
  static const String revoke = 'Remove';
  static const String revokeOthers = 'Remove all other devices';

  static const String emptyTitle = 'No other devices';
  static const String emptyBody = 'You are only signed in on this device.';

  static const String revokeSheetTitle = 'Remove this device?';
  static const String revokeSheetBody =
      'It will be signed out and will need to sign in again.';
  static const String revokeOthersSheetTitle = 'Remove all other devices?';
  static const String revokeOthersSheetBody =
      'Every device except this one will be signed out.';
  static const String revokeConfirm = 'Continue';

  static const String pinTitle = 'Enter your PIN';
  static const String pinBody = 'Confirm your PIN to remove devices.';
  static const String pinIncorrect = 'Your PIN is incorrect.';
  static const String pinLocked = 'Too many incorrect PIN attempts. Try again later.';
  static const String revoked = 'Device removed';
  static const String revokedOthers = 'Other devices removed';
  static const String cannotRemoveCurrent =
      'You cannot remove the device you are using.';
  static const String notFound = 'This device is no longer on your account.';

  static String lastSeen(Duration since) {
    if (since.inMinutes < 1) return lastSeenNow;
    if (since.inHours < 1) return 'Last seen ${since.inMinutes} min ago';
    if (since.inDays < 1) return 'Last seen ${since.inHours} h ago';
    return 'Last seen ${since.inDays} d ago';
  }
}
