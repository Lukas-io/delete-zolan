import 'dart:async';

import 'package:flutter/services.dart';

abstract final class ZlHaptics {
  static void selectionChanged() => unawaited(HapticFeedback.selectionClick());

  static void thresholdCrossed() => unawaited(HapticFeedback.lightImpact());

  static void holdRecognized() => unawaited(HapticFeedback.mediumImpact());

  static void landed() => unawaited(HapticFeedback.lightImpact());

  static void toggled() => unawaited(HapticFeedback.lightImpact());

  static void success() => unawaited(HapticFeedback.mediumImpact());

  static void warning() => unawaited(HapticFeedback.mediumImpact());

  static void error() => unawaited(HapticFeedback.heavyImpact());

  static void sent() => landed();
}
