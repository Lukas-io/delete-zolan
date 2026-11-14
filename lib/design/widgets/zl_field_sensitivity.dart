import 'package:flutter/services.dart';

enum ZlFieldSensitivity {
  secret,
  financial,
  personal,
  free;

  static const Set<String> _secretHints = {AutofillHints.password, AutofillHints.newPassword};

  bool get allowsSuggestions => this == free;

  bool get learnsFromInput => this == free;

  SmartDashesType get smartDashes => allowsSuggestions ? SmartDashesType.enabled : SmartDashesType.disabled;

  SmartQuotesType get smartQuotes => allowsSuggestions ? SmartQuotesType.enabled : SmartQuotesType.disabled;

  Iterable<String>? allowedHints(Iterable<String>? hints) {
    if (hints == null || this != secret) return hints;
    final allowed = hints.where(_secretHints.contains).toList();
    return allowed.isEmpty ? null : allowed;
  }

  static ZlFieldSensitivity forKeyboard(TextInputType? keyboardType, {bool isObscured = false}) {
    if (isObscured) return secret;
    final index = keyboardType?.index;
    final isNumeric = index == TextInputType.number.index || index == TextInputType.phone.index;
    return isNumeric ? financial : personal;
  }
}
