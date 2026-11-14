import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:smart_auth/smart_auth.dart';

class ZlSmsAutofill {
  ZlSmsAutofill({required this.codeLength, required this.onCode});

  static bool isEnabled = true;

  static const int _maxRearms = 3;

  final int codeLength;
  final ValueChanged<String> onCode;

  final SmartAuth _smartAuth = SmartAuth.instance;

  bool _isListening = false;

  bool get isListening => _isListening;

  static bool get isSupported => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  String get _matcher => '(?<!\\d)\\d{$codeLength}(?!\\d)';

  void start() {
    if (!isEnabled || !isSupported || _isListening) return;
    _isListening = true;
    unawaited(_listen(_maxRearms));
  }

  Future<void> stop() async {
    if (!_isListening) return;
    _isListening = false;
    await _smartAuth.removeUserConsentApiListener();
  }

  Future<void> _listen(int rearms) async {
    final result = await _smartAuth.getSmsWithUserConsentApi(matcher: _matcher);
    if (!_isListening) return;
    final code = result.data?.code;
    if (result.isSuccess && code != null) {
      _isListening = false;
      onCode(code);
      return;
    }
    if (result.isSuccess && rearms > 0) {
      await _listen(rearms - 1);
      return;
    }
    _isListening = false;
  }
}
