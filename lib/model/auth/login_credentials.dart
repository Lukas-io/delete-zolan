import 'package:zolan/core/validation/zl_email.dart';

class LoginCredentials {
  const LoginCredentials({required this.identifier, required this.password});

  static const int minPhoneDigits = 7;

  final String identifier;
  final String password;

  bool get isIdentifierValid {
    final value = identifier.trim();
    if (value.contains('@')) return ZlEmail.isValid(value);
    return value.replaceAll(RegExp(r'\D'), '').length >= minPhoneDigits;
  }

  bool get isPasswordValid => password.isNotEmpty;

  bool get isValid => isIdentifierValid && isPasswordValid;
}
