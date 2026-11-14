import 'dart:async';

typedef ZlUserReset = FutureOr<void> Function();

abstract final class ZlUserScope {
  static final Map<String, ZlUserReset> _resets = {};

  static void register(String name, ZlUserReset reset) => _resets[name] = reset;

  static void unregister(String name) => _resets.remove(name);

  static Future<void> resetAll() async {
    for (final reset in List.of(_resets.values)) {
      await reset();
    }
  }
}
