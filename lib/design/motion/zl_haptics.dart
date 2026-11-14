import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

abstract final class ZlHaptics {
  static const Duration _beat = Duration(milliseconds: 80);

  static bool get _isCupertino => defaultTargetPlatform == TargetPlatform.iOS;

  static void selectionChanged() => unawaited(HapticFeedback.selectionClick());

  static void thresholdCrossed() => unawaited(HapticFeedback.lightImpact());

  static void holdRecognized() => unawaited(HapticFeedback.mediumImpact());

  static void landed() => unawaited(HapticFeedback.lightImpact());

  static void toggled() => unawaited(HapticFeedback.selectionClick());

  static void success() {
    if (_isCupertino) {
      _pattern(const [HapticFeedback.lightImpact, HapticFeedback.mediumImpact]);
    } else {
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  static void warning() {
    if (_isCupertino) {
      _pattern(const [HapticFeedback.mediumImpact, HapticFeedback.lightImpact]);
    } else {
      unawaited(HapticFeedback.lightImpact());
    }
  }

  static void error() {
    if (_isCupertino) {
      _pattern(const [HapticFeedback.mediumImpact, HapticFeedback.mediumImpact, HapticFeedback.lightImpact]);
    } else {
      _pattern(const [HapticFeedback.lightImpact, HapticFeedback.mediumImpact]);
    }
  }

  static void sent() => landed();

  static void _pattern(List<Future<void> Function()> beats) {
    for (var i = 0; i < beats.length; i++) {
      final beat = beats[i];
      if (i == 0) {
        unawaited(beat());
      } else {
        Timer(_beat * i, () => unawaited(beat()));
      }
    }
  }
}
