abstract final class ZlPin {
  static const int length = 6;

  static final RegExp _pattern = RegExp(r'^(\d{4}|\d{6})$');
  static final RegExp _repeatedZero = RegExp(r'^0+$');

  static bool isValid(String value) => _pattern.hasMatch(value);

  static bool isRejected(String value) => _repeatedZero.hasMatch(value);
}
