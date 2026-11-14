import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

double onboardingPagePosition(PageController pages, int fallback) {
  if (!pages.hasClients || !pages.position.haveDimensions) return fallback.toDouble();
  return pages.page ?? fallback.toDouble();
}

class OnboardingBeat {
  const OnboardingBeat({
    required this.enter,
    required this.exit,
    this.shift = 0,
    this.rise = 0,
    this.lift = 0,
    this.scaleDrop = 0,
  });

  static const art = OnboardingBeat(
    enter: Interval(0.05, 0.7, curve: ZlMotion.fadeCurve),
    exit: Interval(0.2, 0.9, curve: ZlMotion.fadeExitCurve),
    shift: 52,
    scaleDrop: 0.08,
  );
  static const dots = OnboardingBeat(
    enter: Interval(0.25, 0.8, curve: ZlMotion.fadeCurve),
    exit: Interval(0.05, 0.45, curve: ZlMotion.fadeExitCurve),
    shift: -10,
    rise: 8,
    lift: 4,
  );
  static const title = OnboardingBeat(
    enter: Interval(0.35, 0.9, curve: ZlMotion.fadeCurve),
    exit: Interval(0.05, 0.5, curve: ZlMotion.fadeExitCurve),
    shift: -20,
    rise: 16,
    lift: 8,
  );
  static const body = OnboardingBeat(
    enter: Interval(0.5, 1, curve: ZlMotion.fadeCurve),
    exit: Interval(0, 0.4, curve: ZlMotion.fadeExitCurve),
    shift: -30,
    rise: 22,
    lift: 11,
  );

  final Interval enter;
  final Interval exit;
  final double shift;
  final double rise;
  final double lift;
  final double scaleDrop;

  double presence(double offset) => offset > 0 ? 1 - exit.transform(offset) : enter.transform(1 + offset);
}

class OnboardingChoreo extends StatelessWidget {
  const OnboardingChoreo({
    super.key,
    required this.beat,
    required this.index,
    required this.pages,
    required this.child,
  });

  final OnboardingBeat beat;
  final int index;
  final PageController pages;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isStill = context.reducesMotion;
    final width = MediaQuery.sizeOf(context).width;
    return AnimatedBuilder(
      animation: pages,
      child: child,
      builder: (context, child) {
        final offset = (onboardingPagePosition(pages, index) - index).clamp(-1.0, 1.0);
        if (isStill) {
          return Opacity(
            opacity: 1 - offset.abs(),
            child: Transform.translate(offset: Offset(offset * width, 0), child: child),
          );
        }
        final presence = beat.presence(offset);
        final away = 1 - presence;
        final scale = 1 - beat.scaleDrop * away;
        final dy = offset > 0 ? -away * beat.lift : away * beat.rise;
        return Opacity(
          opacity: presence,
          child: Transform(
            transform: Matrix4.diagonal3Values(scale, scale, 1)..setTranslationRaw(offset * beat.shift, dy, 0),
            alignment: Alignment.center,
            child: child,
          ),
        );
      },
    );
  }
}
