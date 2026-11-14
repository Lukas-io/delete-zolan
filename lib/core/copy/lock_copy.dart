abstract final class LockCopy {
  static const String unlockRowTitle = 'Unlock with biometrics';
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

  static String unlockWith(String method) => 'Unlock with $method';
}
