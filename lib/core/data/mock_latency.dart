import 'dart:math';

abstract final class MockLatency {
  static final Random _random = Random();

  static Future<void> wait() {
    final milliseconds = 500 + _random.nextInt(300);
    return Future<void>.delayed(Duration(milliseconds: milliseconds));
  }
}
