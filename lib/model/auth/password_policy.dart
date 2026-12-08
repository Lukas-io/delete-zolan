import 'package:zolan/core/copy/auth_signup_copy.dart';

enum PasswordRule {
  minLength,
  uppercase,
  lowercase,
  number,
  symbol;

  String get label => switch (this) {
    PasswordRule.minLength => AuthSignupCopy.ruleMinLength,
    PasswordRule.uppercase => AuthSignupCopy.ruleUppercase,
    PasswordRule.lowercase => AuthSignupCopy.ruleLowercase,
    PasswordRule.number => AuthSignupCopy.ruleNumber,
    PasswordRule.symbol => AuthSignupCopy.ruleSymbol,
  };
}

class PasswordPolicy {
  const PasswordPolicy({required this.minLength, required this.rules});

  final int minLength;
  final List<PasswordRule> rules;

  static final RegExp _upper = RegExp(r'[A-Z]');
  static final RegExp _lower = RegExp(r'[a-z]');
  static final RegExp _number = RegExp(r'\d');
  static final RegExp _symbol = RegExp(r'[^A-Za-z0-9\s]');

  bool isMet(PasswordRule rule, String password) => switch (rule) {
    PasswordRule.minLength => password.length >= minLength,
    PasswordRule.uppercase => _upper.hasMatch(password),
    PasswordRule.lowercase => _lower.hasMatch(password),
    PasswordRule.number => _number.hasMatch(password),
    PasswordRule.symbol => _symbol.hasMatch(password),
  };

  bool isSatisfiedBy(String password) => rules.every((rule) => isMet(rule, password));
}
