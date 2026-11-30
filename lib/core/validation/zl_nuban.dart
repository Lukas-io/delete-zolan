import 'package:zolan/core/copy/payment_safety_copy.dart';
import 'package:zolan/core/validation/zl_validation.dart';

abstract final class ZlNuban {
  static const int length = 10;

  static final RegExp _digits = RegExp(r'^\d{10}$');

  static ZlValidation validate(String value) {
    return _digits.hasMatch(value)
        ? const ZlValidation.valid()
        : const ZlValidation.invalid(PaymentSafetyCopy.nubanInvalid);
  }
}
