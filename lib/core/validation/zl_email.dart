abstract final class ZlEmail {
  static final RegExp _pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static bool isValid(String value) => _pattern.hasMatch(value);
}
