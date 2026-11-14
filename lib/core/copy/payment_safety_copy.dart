import 'package:zolan/model/payment/payment_preview.dart';

abstract final class PaymentSafetyCopy {
  static const String bvnInvalid = 'A BVN is exactly 11 digits.';
  static const String nubanInvalid = 'An account number is exactly 10 digits.';
  static const String ibanInvalid = 'Check this IBAN. It does not look right.';
  static const String cnyAccountInvalid = 'A bank account number is 12 to 19 digits.';
  static const String cnyWalletInvalid = 'Check this ID. It does not look right.';

  static const String payeeMismatchTitle = 'Name does not match';
  static const String payeeMismatchBody =
      'The name on this account is different from the name you entered. Go back and check the details.';
  static const String blockedHint = 'You cannot continue until this is resolved.';

  static String noticeTitle(ServerNoticeKind kind) {
    return switch (kind) {
      ServerNoticeKind.firstPayment => 'First payment',
      ServerNoticeKind.beneficiaryCoolingOff => 'New recipient',
      ServerNoticeKind.newDeviceCoolingOff => 'New device',
      ServerNoticeKind.limitExceeded => 'Limit reached',
      ServerNoticeKind.unusualActivity => 'Unusual activity',
      ServerNoticeKind.other => 'Please note',
    };
  }
}
