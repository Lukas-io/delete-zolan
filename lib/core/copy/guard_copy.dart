import 'package:zolan/model/common/device_signals.dart';

abstract final class GuardCopy {
  static const String kybRequiredTitle = 'Verify your business';
  static const String kybRequiredBody = 'In order to proceed, we need you to complete our KYB process';
  static const String kybRequiredAction = 'Verify';

  static const String channelDisabledTitle = 'Not available right now';
  static const String channelDisabledBody = 'This option is switched off at the moment. Try again later.';
  static const String channelUnavailable = 'Unavailable';

  static const String deviceRestrictedTitle = 'This device is restricted';
  static const String deviceRestrictedBody =
      'Money actions are not available on this device. Contact support if you think this is a mistake.';

  static const String unavailableTitle = 'Could not check your access';
  static const String unavailableBody =
      'We could not confirm what you can do right now. Check your connection and try again.';

  static const String maintenanceTitle = 'Zolan is down for maintenance';
  static const String maintenanceBody = 'We are making improvements. Please try again shortly.';

  static const String updateTitle = 'Update Zolan to continue';
  static const String updateBody =
      'This version is no longer supported. Install the latest version from the official store.';
  static const String updateAction = 'Update';

  static const String integritySuspicious = 'This device looks unusual. Some features may be limited.';
  static const String integrityCompromised = 'This device is rooted or jailbroken, which puts your money at risk.';
  static const String integrityTampered =
      'This copy of Zolan has been modified. Install it again from the official store.';
  static const String restrictedBanner = 'This device is restricted. Money actions are not available.';

  static String integrityBanner(IntegrityLevel level) => switch (level) {
    IntegrityLevel.clean => '',
    IntegrityLevel.suspicious => integritySuspicious,
    IntegrityLevel.compromised => integrityCompromised,
    IntegrityLevel.tampered => integrityTampered,
  };
}
