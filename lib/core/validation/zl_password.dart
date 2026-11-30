abstract final class ZlPassword {
  static const int minLength = 8;

  static bool meetsMinimum(String value) => value.length >= minLength;
}
