import 'package:zolan/design/motion/zl_motion.dart';

abstract final class ZlBarMotion {
  static const double revealStart = 6;
  static const double revealExtent = 10;
  static const double swapLead = 2;
  static const double swapHysteresis = 4;
  static const double fallbackSwapOffset = 16;
  static const double collapseExtent = 24;
  static const double collapseRise = 10;
  static const double collapseScale = 0.88;
  static const double titleRise = 8;
  static const double stretchGain = 0.03;
  static const double stretchSpan = 44;
  static const double stretchMax = 1.1;

  static const Duration titleIn = ZlMotion.standard;
  static const Duration titleOut = ZlMotion.quick;
  static const Duration titleRiseDuration = ZlMotion.handoff;

  static double revealFor(double pixels) => ((pixels - revealStart) / revealExtent).clamp(0.0, 1.0);

  static double collapseFor(double pixels) => (pixels / collapseExtent).clamp(0.0, 1.0);
}
