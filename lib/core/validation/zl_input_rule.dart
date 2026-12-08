import 'package:zolan/core/validation/zl_validation.dart';

class ZlInputRule {
  const ZlInputRule({required this.pattern, required this.message, this.minLength, this.maxLength});

  final String pattern;
  final String message;
  final int? minLength;
  final int? maxLength;

  bool hasMinimum(String value) => value.length >= (minLength ?? 1);

  ZlValidation validate(String value) {
    final min = minLength;
    final max = maxLength;
    final isLengthValid = (min == null || value.length >= min) && (max == null || value.length <= max);
    return isLengthValid && RegExp(pattern).hasMatch(value)
        ? const ZlValidation.valid()
        : ZlValidation.invalid(message);
  }
}
