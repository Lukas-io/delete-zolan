import 'package:zolan/core/copy/auth_signup_copy.dart';

enum SignupPasswordRule {
  minLength(AuthSignupCopy.ruleMinLength),
  number(AuthSignupCopy.ruleNumber),
  letter(AuthSignupCopy.ruleLetter),
  symbol(AuthSignupCopy.ruleSymbol);

  const SignupPasswordRule(this.label);

  final String label;

  static const int minimumLength = 8;

  static final RegExp _number = RegExp(r'\d');
  static final RegExp _letter = RegExp(r'[A-Za-z]');
  static final RegExp _symbol = RegExp(r'[^A-Za-z0-9\s]');

  bool isMet(String password) => switch (this) {
    SignupPasswordRule.minLength => password.length >= minimumLength,
    SignupPasswordRule.number => _number.hasMatch(password),
    SignupPasswordRule.letter => _letter.hasMatch(password),
    SignupPasswordRule.symbol => _symbol.hasMatch(password),
  };
}
