abstract final class LockCopy {
  static const String devicesRowTitle = 'Devices';

  static const String faceId = 'Face ID';
  static const String touchId = 'Touch ID';
  static const String fingerprint = 'fingerprint';
  static const String faceUnlock = 'face unlock';
  static const String biometrics = 'biometrics';

  static const String enableReason = 'Confirm it is you to turn on biometric unlock.';
  static const String unlockReason = 'Unlock Zolan';
  static const String enableFailed = 'Biometric unlock was not turned on.';
  static const String unavailable = 'Biometrics are not available on this device.';

  static const String offerConfirm = 'Turn on';
  static const String offerLater = 'Maybe later';

  static String offerTitle(String method) => 'Log in faster with $method?';
  static String offerBody(String method) => 'Use $method instead of typing your passcode next time you log in.';
  static const String logInWithPin = 'Log in with PIN';
  static String logInWith(String method) => 'Log in with $method';
  static String unlockWith(String method) => 'Unlock with $method';
}
