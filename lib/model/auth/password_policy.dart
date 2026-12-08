import 'package:zolan/core/l10n/zl_l10n.dart';

enum PasswordRule {
  minLength,
  uppercase,
  lowercase,
  letter,
  number,
  symbol;

  String get label => switch (this) {
    PasswordRule.minLength => ZlL10n.strings.authSignupRuleMinLength,
    PasswordRule.uppercase => ZlL10n.strings.authSignupRuleUppercase,
    PasswordRule.lowercase => ZlL10n.strings.authSignupRuleLowercase,
    PasswordRule.letter => ZlL10n.strings.authSignupRuleLetter,
    PasswordRule.number => ZlL10n.strings.authSignupRuleNumber,
    PasswordRule.symbol => ZlL10n.strings.authSignupRuleSymbol,
  };

  String get sentence => switch (this) {
    PasswordRule.minLength => ZlL10n.strings.authSignupRuleMinLength,
    PasswordRule.uppercase => ZlL10n.strings.authSignupSentenceUppercase,
    PasswordRule.lowercase => ZlL10n.strings.authSignupSentenceLowercase,
    PasswordRule.letter => ZlL10n.strings.authSignupSentenceLetter,
    PasswordRule.number => ZlL10n.strings.authSignupSentenceNumber,
    PasswordRule.symbol => ZlL10n.strings.authSignupSentenceSymbol,
  };
}

class PasswordPolicy {
  const PasswordPolicy({required this.minLength, required this.rules});

  final int minLength;
  final List<PasswordRule> rules;

  static final RegExp _upper = RegExp(r'[A-Z]');
  static final RegExp _lower = RegExp(r'[a-z]');
  static final RegExp _letter = RegExp(r'[A-Za-z]');
  static final RegExp _number = RegExp(r'\d');
  static final RegExp _symbol = RegExp(r'[^A-Za-z0-9\s]');

  bool isMet(PasswordRule rule, String password) => switch (rule) {
    PasswordRule.minLength => password.length >= minLength,
    PasswordRule.uppercase => _upper.hasMatch(password),
    PasswordRule.lowercase => _lower.hasMatch(password),
    PasswordRule.letter => _letter.hasMatch(password),
    PasswordRule.number => _number.hasMatch(password),
    PasswordRule.symbol => _symbol.hasMatch(password),
  };

  bool isSatisfiedBy(String password) => rules.every((rule) => isMet(rule, password));
}
