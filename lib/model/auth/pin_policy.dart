class PinPolicy {
  const PinPolicy({required this.length, this.rejectedPatterns = const []});

  final int length;
  final List<String> rejectedPatterns;

  static final RegExp _digits = RegExp(r'^\d+$');

  bool isValid(String value) => value.length == length && _digits.hasMatch(value);

  bool isRejected(String value) => rejectedPatterns.any((pattern) => RegExp(pattern).hasMatch(value));
}
