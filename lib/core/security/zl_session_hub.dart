import 'dart:async';

import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/log/zl_log.dart';

enum ZlSessionEndReason {
  loggedOut,
  expired,
  revoked,
  otherDevice,
  suspended,
  deleted,
  pinLocked,
  deviceRevoked,
  passwordRequired;

  bool get isUserInitiated => this == loggedOut || this == deleted || this == passwordRequired;
}

typedef ZlSessionTeardown = FutureOr<void> Function(ZlSessionEndReason reason);

class ZlSessionHub {
  final Map<String, ZlSessionTeardown> _teardowns = {};
  final StreamController<ZlSessionEndReason> _ended = StreamController<ZlSessionEndReason>.broadcast();
  bool _isEnding = false;
  int _generation = 0;

  bool get isEnding => _isEnding;

  int get generation => _generation;

  Stream<ZlSessionEndReason> get ended => _ended.stream;

  void register(String name, ZlSessionTeardown teardown) => _teardowns[name] = teardown;

  void unregister(String name) => _teardowns.remove(name);

  void endFor(ZlErrorCode code) {
    final reason = reasonFor(code);
    if (reason != null) unawaited(end(reason));
  }

  Future<void> end(ZlSessionEndReason reason) async {
    if (_isEnding) return;
    _isEnding = true;
    _generation++;
    try {
      for (final entry in _teardowns.entries.toList()) {
        await _runTeardown(entry.key, entry.value, reason);
      }
    } finally {
      _isEnding = false;
    }
    _ended.add(reason);
  }

  static ZlSessionEndReason? reasonFor(ZlErrorCode code) => switch (code) {
    ZlErrorCode.sessionExpired => ZlSessionEndReason.expired,
    ZlErrorCode.sessionRevoked => ZlSessionEndReason.revoked,
    ZlErrorCode.accountSuspended => ZlSessionEndReason.suspended,
    ZlErrorCode.pinLocked => ZlSessionEndReason.pinLocked,
    _ => null,
  };

  Future<void> _runTeardown(String name, ZlSessionTeardown teardown, ZlSessionEndReason reason) async {
    try {
      await teardown(reason);
    } catch (error, stack) {
      ZlLog.warn('session_hub.teardown_failed', {'name': name, 'type': error.runtimeType.toString()});
      ZlLog.error(error, stack);
    }
  }
}
