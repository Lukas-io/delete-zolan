import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';

@immutable
class ZlPhoneRule {
  const ZlPhoneRule({required this.dial, required this.iso, required this.length, required this.groups});

  final String dial;
  final IsoCode? iso;
  final int length;
  final List<int> groups;
}

abstract final class ZlPhoneFormat {
  static const int maxDigits = 15;

  static const ZlPhoneRule fallbackRule = ZlPhoneRule(dial: '', iso: null, length: maxDigits, groups: [3, 3, 3, 3, 3]);

  static const List<ZlPhoneRule> rules = [
    ZlPhoneRule(dial: '+234', iso: IsoCode.NG, length: 10, groups: [3, 3, 4]),
    ZlPhoneRule(dial: '+233', iso: IsoCode.GH, length: 9, groups: [2, 3, 4]),
    ZlPhoneRule(dial: '+27', iso: IsoCode.ZA, length: 9, groups: [2, 3, 4]),
    ZlPhoneRule(dial: '+254', iso: IsoCode.KE, length: 9, groups: [3, 3, 3]),
    ZlPhoneRule(dial: '+1', iso: IsoCode.US, length: 10, groups: [3, 3, 4]),
    ZlPhoneRule(dial: '+86', iso: IsoCode.CN, length: 11, groups: [3, 4, 4]),
  ];

  static final RegExp _nonDigits = RegExp(r'\D');
  static final RegExp _leadingZeros = RegExp(r'^0+');

  static ZlPhoneRule ruleOf(String dial) {
    final normalized = dial.startsWith('+') ? dial : '+$dial';
    for (final rule in rules) {
      if (rule.dial == normalized) return rule;
    }
    return fallbackRule;
  }

  static String digitsOf(String input) => input.replaceAll(_nonDigits, '');

  static String nationalDigits(String input, String dial) {
    final digits = digitsOf(input).replaceFirst(_leadingZeros, '');
    final length = ruleOf(dial).length;
    return digits.length > length ? digits.substring(0, length) : digits;
  }

  static String? withoutDial(String input, String dial) {
    final trimmed = input.trim();
    final dialDigits = digitsOf(ruleOf(dial).dial);
    if (dialDigits.isEmpty) return null;
    final digits = digitsOf(trimmed);
    final international = trimmed.startsWith('+') || trimmed.startsWith('00');
    final body = trimmed.startsWith('00') ? digits.replaceFirst(RegExp(r'^00'), '') : digits;
    if (!body.startsWith(dialDigits)) return null;
    final rest = body.substring(dialDigits.length);
    final overflow = digits.replaceFirst(_leadingZeros, '').length > ruleOf(dial).length;
    return international || overflow ? rest : null;
  }

  static String format(String input, String dial) {
    final digits = nationalDigits(input, dial);
    final rule = ruleOf(dial);
    return _libraryFormat(rule, digits) ?? _groupFormat(rule.groups, digits);
  }

  static String e164(String dial, String input) {
    final normalized = dial.startsWith('+') ? dial : '+$dial';
    return '$normalized${nationalDigits(input, dial)}';
  }

  static bool isComplete(String input, String dial) {
    return nationalDigits(input, dial).length == ruleOf(dial).length;
  }

  static bool isTooLong(String input, String dial) {
    final digits = digitsOf(input).replaceFirst(_leadingZeros, '');
    return digits.length > ruleOf(dial).length;
  }

  static String? _libraryFormat(ZlPhoneRule rule, String digits) {
    final iso = rule.iso;
    if (iso == null || digits.isEmpty) return null;
    try {
      final formatted = PhoneNumber(isoCode: iso, nsn: digits).formatNsn().replaceFirst(RegExp(r'\D+$'), '');
      final sameDigits = digitsOf(formatted) == digits;
      return sameDigits ? formatted : null;
    } catch (_) {
      return null;
    }
  }

  static String _groupFormat(List<int> groups, String digits) {
    final parts = <String>[];
    var start = 0;
    for (final size in groups) {
      if (start >= digits.length) break;
      final end = (start + size).clamp(0, digits.length);
      parts.add(digits.substring(start, end));
      start = end;
    }
    if (start < digits.length) parts.add(digits.substring(start));
    return parts.join(' ');
  }
}

class ZlPhoneFormatter extends TextInputFormatter {
  const ZlPhoneFormatter(this.dial);

  final String dial;

  static final RegExp _nonDigits = RegExp(r'\D');

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final raw = newValue.text;
    final rawCaret = _caretOf(newValue);
    var digits = raw.replaceAll(_nonDigits, '');
    var caretDigits = raw.substring(0, rawCaret).replaceAll(_nonDigits, '').length;

    final pasted = ZlPhoneFormat.withoutDial(raw, dial);
    if (pasted != null) {
      digits = pasted;
      caretDigits = pasted.length;
    } else if (_removedOnlyPunctuation(oldValue, newValue, digits) && caretDigits > 0) {
      digits = digits.replaceRange(caretDigits - 1, caretDigits, '');
      caretDigits -= 1;
    }

    final zeros = digits.length - digits.replaceFirst(RegExp(r'^0+'), '').length;
    digits = digits.substring(zeros);
    caretDigits = (caretDigits - zeros).clamp(0, digits.length);

    final limit = ZlPhoneFormat.ruleOf(dial).length;
    if (digits.length > limit) digits = digits.substring(0, limit);
    caretDigits = caretDigits.clamp(0, digits.length);

    final text = ZlPhoneFormat.format(digits, dial);
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: _offsetAfterDigits(text, caretDigits)),
    );
  }

  int _caretOf(TextEditingValue value) {
    final offset = value.selection.extentOffset;
    if (offset < 0 || offset > value.text.length) return value.text.length;
    return offset;
  }

  bool _removedOnlyPunctuation(TextEditingValue oldValue, TextEditingValue newValue, String digits) {
    final removed = oldValue.text.length - newValue.text.length;
    final start = newValue.selection.baseOffset;
    if (removed <= 0 || start < 0 || start + removed > oldValue.text.length) return false;
    final sameWithoutRange = oldValue.text.replaceRange(start, start + removed, '') == newValue.text;
    return sameWithoutRange && digits == oldValue.text.replaceAll(_nonDigits, '');
  }

  int _offsetAfterDigits(String text, int digitCount) {
    if (digitCount <= 0) return 0;
    var seen = 0;
    for (var i = 0; i < text.length; i++) {
      if (text.codeUnitAt(i) >= 0x30 && text.codeUnitAt(i) <= 0x39) seen++;
      if (seen == digitCount) return i + 1;
    }
    return text.length;
  }
}
