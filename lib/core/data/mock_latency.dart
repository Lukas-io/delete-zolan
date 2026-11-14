import 'dart:math';

import 'package:zolan/core/copy/debug_copy.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';

abstract final class MockLatency {
  static final Random _random = Random();

  static void Function(ZlErrorCode code)? onSessionEnd;

  static Future<void> wait() async {
    final milliseconds = 500 + _random.nextInt(300);
    await Future<void>.delayed(Duration(milliseconds: milliseconds));
    _throwSelectedError();
  }

  static void _throwSelectedError() {
    final sessionCode = _consumeSessionOutcome();
    if (sessionCode != null) {
      onSessionEnd?.call(sessionCode);
      throw ZlApiException(DebugCopy.messageFor(sessionCode), code: sessionCode);
    }
    if (MockSwitches.maintenance.value) {
      throw const ZlApiException(DebugCopy.maintenanceMessage, code: ZlErrorCode.maintenance);
    }
    if (MockSwitches.forceUpdate.value) {
      throw const ZlApiException(DebugCopy.upgradeRequired, code: ZlErrorCode.upgradeRequired);
    }
  }

  static ZlErrorCode? _consumeSessionOutcome() {
    final outcome = MockSwitches.sessionOutcome.value;
    if (outcome == MockSessionOutcome.ok) return null;
    MockSwitches.sessionOutcome.value = MockSessionOutcome.ok;
    return switch (outcome) {
      MockSessionOutcome.expireNext => ZlErrorCode.sessionExpired,
      MockSessionOutcome.revokeNext => ZlErrorCode.sessionRevoked,
      MockSessionOutcome.suspendNext => ZlErrorCode.accountSuspended,
      MockSessionOutcome.ok => null,
    };
  }
}
