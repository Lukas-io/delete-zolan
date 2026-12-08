import 'package:flutter/services.dart';
import 'package:phone_numbers_parser/phone_numbers_parser.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/model/common/zl_country.dart';

abstract final class ZlPhoneFormat {
  static const int maxDigits = 15;

  static const List<int> fallbackGroups = [3, 3, 3, 3, 3];

  static final RegExp _nonDigits = RegExp(r'\D');
  static final RegExp _leadingZeros = RegExp(r'^0+');

  static int lengthOf(String dial) => ZlCountries.to.findByDial(dial)?.phoneLength ?? maxDigits;

  static String digitsOf(String input) => input.replaceAll(_nonDigits, '');

  static String nationalDigits(String input, String dial) {
    final digits = digitsOf(input).replaceFirst(_leadingZeros, '');
    final length = lengthOf(dial);
    return digits.length > length ? digits.substring(0, length) : digits;
  }

  static String? withoutDial(String input, String dial) {
    final trimmed = input.trim();
    final country = ZlCountries.to.findByDial(dial);
    if (country == null) return null;
    final dialDigits = digitsOf(country.dial);
    final digits = digitsOf(trimmed);
    final international = trimmed.startsWith('+') || trimmed.startsWith('00');
    final body = trimmed.startsWith('00') ? digits.replaceFirst(RegExp(r'^00'), '') : digits;
    if (!body.startsWith(dialDigits)) return null;
    final rest = body.substring(dialDigits.length);
    final overflow = digits.replaceFirst(_leadingZeros, '').length > country.phoneLength;
    return international || overflow ? rest : null;
  }

  static String format(String input, String dial) {
    final digits = nationalDigits(input, dial);
    final country = ZlCountries.to.findByDial(dial);
    if (country == null) return _groupFormat(fallbackGroups, digits);
    return _libraryFormat(country, digits) ?? _groupFormat(country.phoneGroups, digits);
  }

  static String e164(String dial, String input) {
    final normalized = dial.startsWith('+') ? dial : '+$dial';
    return '$normalized${nationalDigits(input, dial)}';
  }

  static bool isComplete(String input, String dial) {
    return nationalDigits(input, dial).length == lengthOf(dial);
  }

  static bool isTooLong(String input, String dial) {
    final digits = digitsOf(input).replaceFirst(_leadingZeros, '');
    return digits.length > lengthOf(dial);
  }

  static String? _libraryFormat(ZlCountry country, String digits) {
    if (digits.isEmpty) return null;
    try {
      final formatted = PhoneNumber(isoCode: IsoCode.values.byName(country.code), nsn: digits).formatNsn().replaceFirst(RegExp(r'\D+$'), '');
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

    final limit = ZlPhoneFormat.lengthOf(dial);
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
