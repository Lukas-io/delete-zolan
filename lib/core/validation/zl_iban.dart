import 'package:zolan/core/copy/payment_safety_copy.dart';
import 'package:zolan/core/validation/zl_validation.dart';

abstract final class ZlIban {
  static const int minLength = 15;
  static const int maxLength = 34;
  static const int _modulus = 97;

  static final RegExp _shape = RegExp(r'^[A-Z]{2}\d{2}[A-Z0-9]+$');

  static ZlValidation validate(String value) {
    final compact = value.replaceAll(RegExp(r'\s'), '').toUpperCase();
    final isShaped = compact.length >= minLength && compact.length <= maxLength && _shape.hasMatch(compact);
    final isValid = isShaped && _remainder(compact.substring(4) + compact.substring(0, 4)) == 1;
    return isValid ? const ZlValidation.valid() : const ZlValidation.invalid(PaymentSafetyCopy.ibanInvalid);
  }

  static int _remainder(String rearranged) {
    var remainder = 0;
    for (final unit in rearranged.codeUnits) {
      final digits = unit >= 65 ? (unit - 55).toString() : String.fromCharCode(unit);
      for (final digit in digits.codeUnits) {
        remainder = (remainder * 10 + (digit - 48)) % _modulus;
      }
    }
    return remainder;
  }
}
