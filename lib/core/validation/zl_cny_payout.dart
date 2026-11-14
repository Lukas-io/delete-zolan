import 'package:zolan/core/copy/payment_safety_copy.dart';
import 'package:zolan/core/validation/zl_validation.dart';

abstract final class ZlCnyPayout {
  static const int minAccountLength = 12;
  static const int maxAccountLength = 19;

  static final RegExp _account = RegExp(r'^\d{12,19}$');
  static final RegExp _walletId = RegExp(r'^\S{3,64}$');

  static ZlValidation validateAccount(String value) {
    return _account.hasMatch(value)
        ? const ZlValidation.valid()
        : const ZlValidation.invalid(PaymentSafetyCopy.cnyAccountInvalid);
  }

  static ZlValidation validateWalletId(String value) {
    return _walletId.hasMatch(value)
        ? const ZlValidation.valid()
        : const ZlValidation.invalid(PaymentSafetyCopy.cnyWalletInvalid);
  }
}
