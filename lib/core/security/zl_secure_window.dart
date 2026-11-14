import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/log/zl_log.dart';

abstract final class ZlSecureWindow {
  static const MethodChannel _channel = MethodChannel('zolan/secure_window');
  static const EventChannel _capturedChannel = EventChannel('zolan/secure_window/captured');
  static const EventChannel _screenshotChannel = EventChannel('zolan/secure_window/screenshot');

  static final StreamController<bool> _capturedEvents = StreamController<bool>.broadcast();
  static final StreamController<void> _screenshotEvents = StreamController<void>.broadcast();
  static final ValueNotifier<bool> _exposure = ValueNotifier<bool>(false);

  static int _secureHolders = 0;
  static bool _isCaptured = false;
  static bool _isListening = false;

  static Future<void> protectApp() => _invoke('protectApp', const {});

  static Future<void> setSecure(bool enabled) => _invoke('setSecure', {'enabled': enabled});

  static void acquire() {
    _secureHolders++;
    ZlLog.debug('secure_window.acquire', {'holders': _secureHolders});
    if (_secureHolders == 1) unawaited(setSecure(true));
  }

  static void release() {
    if (_secureHolders == 0) return;
    _secureHolders--;
    ZlLog.debug('secure_window.release', {'holders': _secureHolders});
    if (_secureHolders == 0) unawaited(setSecure(false));
  }

  static bool get isShielded => _secureHolders > 0;

  static Future<void> setCoverEnabled(bool enabled) => _invoke('setCoverEnabled', {'enabled': enabled});

  static bool get debugForceCaptured => kDebugMode && MockSwitches.forceCaptured.value;

  static ValueListenable<bool> get exposure {
    _listen();
    return _exposure;
  }

  static Stream<bool> get isCaptured {
    _listen();
    return Stream<bool>.multi((controller) {
      controller.add(_isCaptured);
      final subscription = _capturedEvents.stream.listen(controller.add);
      controller.onCancel = subscription.cancel;
    }, isBroadcast: true);
  }

  static Stream<void> get screenshotTaken {
    _listen();
    return _screenshotEvents.stream;
  }

  static Future<void> refreshCaptured() async {
    if (!_hasCaptureSignal) return;
    _setCaptured(await _readCaptured());
  }

  static bool get _hasCaptureSignal => defaultTargetPlatform == TargetPlatform.iOS;

  static void _listen() {
    if (_isListening) return;
    _isListening = true;
    MockSwitches.forceCaptured.listen((_) => _publishExposure());
    if (!_hasCaptureSignal) return;
    _capturedChannel.receiveBroadcastStream().listen((value) => _setCaptured(value == true));
    _screenshotChannel.receiveBroadcastStream().listen((_) => _screenshotEvents.add(null));
    unawaited(refreshCaptured());
  }

  static void _setCaptured(bool value) {
    if (value != _isCaptured) {
      _isCaptured = value;
      _capturedEvents.add(value);
    }
    _publishExposure();
  }

  static void _publishExposure() => _exposure.value = _isCaptured || debugForceCaptured;

  static Future<bool> _readCaptured() async {
    try {
      return await _channel.invokeMethod<bool>('isCaptured') ?? false;
    } on PlatformException catch (error) {
      ZlLog.warn('secure_window.capture_read_failed', {'platformCode': error.code});
      return false;
    } on MissingPluginException {
      return false;
    }
  }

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
