import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/model/account/delete_reason.dart';
import 'package:zolan/model/account/trusted_device.dart';
import 'package:zolan/model/auth/password_policy.dart';
import 'package:zolan/model/auth/pin_policy.dart';

abstract final class MockIdentity {
  static const String accessToken = 'mock-access-token';
  static const String refreshToken = 'mock-refresh-token';
  static const String challengeId = 'mock-challenge';
  static const String authenticatorChallengeId = 'mock-authenticator-challenge';

  static const String existingEmail = 'exists@zolan.app';
  static const String wrongPassword = 'wrong';
  static const Set<String> rejectedCodes = {'0000', '000000'};
  static const Set<int> codeLengths = {4, 6};

  static const int otpLength = 6;

  static const PinPolicy pinPolicy = PinPolicy(length: 6, rejectedPatterns: [r'^0+$']);

  static const PasswordPolicy individualPasswordPolicy = PasswordPolicy(
    minLength: 8,
    rules: [
      PasswordRule.minLength,
      PasswordRule.uppercase,
      PasswordRule.lowercase,
      PasswordRule.number,
      PasswordRule.symbol,
    ],
  );

  static const PasswordPolicy businessPasswordPolicy = PasswordPolicy(
    minLength: 8,
    rules: [PasswordRule.minLength, PasswordRule.number, PasswordRule.letter, PasswordRule.symbol],
  );

  static const List<DeleteReason> deleteReasons = [
    DeleteReason(id: 'no_longer_needed', label: AccountCopy.reasonNoLongerNeeded),
    DeleteReason(id: 'switching', label: AccountCopy.reasonSwitching),
    DeleteReason(id: 'mistake', label: AccountCopy.reasonMistake),
    DeleteReason(id: 'not_satisfied', label: AccountCopy.reasonNotSatisfied),
    DeleteReason(id: 'trouble', label: AccountCopy.reasonTrouble),
    DeleteReason(id: 'others', label: AccountCopy.reasonOthers, isOthers: true),
  ];

  static const String bothChannelsDetail = '₦50.00 Monthly';

  static const Map<String, String> channelTitles = {'email': 'Email', 'both': 'Both SMS and Email', 'sms': 'SMS'};

  static const String currentDeviceName = 'This phone';
  static const String newDeviceNotice = 'This is a new device. Your account may apply extra checks on it for now.';

  static List<TrustedDevice> otherDevices(DateTime now) => [
    TrustedDevice(
      id: 'mock-device-1',
      name: 'iPhone 14',
      platform: DevicePlatform.ios,
      lastSeen: now.subtract(const Duration(hours: 3)),
    ),
    TrustedDevice(
      id: 'mock-device-2',
      name: 'Pixel 7',
      platform: DevicePlatform.android,
      lastSeen: now.subtract(const Duration(days: 6)),
    ),
  ];
}
