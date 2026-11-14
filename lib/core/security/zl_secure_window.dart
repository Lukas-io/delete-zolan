import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:zolan/core/log/zl_log.dart';

abstract final class ZlSecureWindow {
  static const MethodChannel _channel = MethodChannel('zolan/secure_window');
  static const EventChannel _capturedChannel = EventChannel('zolan/secure_window/captured');
  static const EventChannel _screenshotChannel = EventChannel('zolan/secure_window/screenshot');
  static int _secureHolders = 0;

  static Future<void> protectApp() => _invoke('protectApp', const {});

  static Future<void> setSecure(bool enabled) => _invoke('setSecure', {'enabled': enabled});

  static void acquire() {
    _secureHolders++;
    if (_secureHolders == 1) unawaited(setSecure(true));
  }

  static void release() {
    if (_secureHolders == 0) return;
    _secureHolders--;
    if (_secureHolders == 0) unawaited(setSecure(false));
  }

  static Future<void> setCoverEnabled(bool enabled) => _invoke('setCoverEnabled', {'enabled': enabled});

  static Future<bool> get isCapturedNow async {
    if (!_hasCaptureSignal) return false;
    try {
      return await _channel.invokeMethod<bool>('isCaptured') ?? false;
    } on PlatformException catch (error) {
      ZlLog.warn('secure_window.capture_read_failed', {'platformCode': error.code});
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Stream<bool> get isCaptured async* {
    if (!_hasCaptureSignal) {
      yield false;
      return;
    }
    yield await isCapturedNow;
    yield* _capturedChannel.receiveBroadcastStream().map((value) => value == true);
  }

  static Stream<void> get screenshotTaken {
    if (!_hasCaptureSignal) return const Stream<void>.empty();
    return _screenshotChannel.receiveBroadcastStream().map((_) {});
  }

  static bool get _hasCaptureSignal => defaultTargetPlatform == TargetPlatform.iOS;

  static Future<void> _invoke(String method, Map<String, Object?> arguments) async {
    try {
      await _channel.invokeMethod<void>(method, arguments);
    } on PlatformException catch (error) {
      ZlLog.warn('secure_window.call_failed', {'method': method, 'platformCode': error.code});
    } on MissingPluginException {
      ZlLog.warn('secure_window.channel_missing', {'method': method});
    }
  }
}
