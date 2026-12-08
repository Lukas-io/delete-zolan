import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:zolan/core/log/zl_log.dart';

abstract final class ZlCrashReporter {
  static const bool collects = !kDebugMode;

  static FirebaseCrashlytics get _crashlytics => FirebaseCrashlytics.instance;

  static Future<void> install() async {
    await _crashlytics.setCrashlyticsCollectionEnabled(collects);
    FlutterError.onError = _onFlutterError;
    PlatformDispatcher.instance.onError = _onUncaught;
    ZlLog.reporter = _onLog;
  }

  static void _onFlutterError(FlutterErrorDetails details) {
    FlutterError.presentError(details);
    _record(details.exception, details.stack, fatal: !details.silent);
  }

  static bool _onUncaught(Object error, StackTrace stack) {
    _record(error, stack, fatal: true);
    return true;
  }

  static void _onLog(ZlLogRecord record) {
    if (!collects) return;
    switch (record.level) {
      case ZlLogLevel.error:
        _crashlytics.recordError(record.message, StackTrace.fromString(record.stack ?? ''), printDetails: false);
      case ZlLogLevel.warn:
        _crashlytics.log(record.message);
      case ZlLogLevel.debug:
        return;
    }
  }

  static void _record(Object error, StackTrace? stack, {required bool fatal}) {
    if (!collects) return;
    _crashlytics.recordError(
      '${error.runtimeType}: ${ZlRedactor.redactText('$error')}',
      StackTrace.fromString(ZlRedactor.redactText('${stack ?? StackTrace.empty}')),
      fatal: fatal,
      printDetails: false,
    );
  }
}
