import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

typedef OnboardingPose = ({double opacity, double scale, double dy});

class OnboardingBeat {
  OnboardingBeat({
    required double enterBegin,
    required double enterEnd,
    required double exitEnd,
    this.rise = 0,
    this.lift = 0,
    this.enterDrop = 0,
    this.exitDrop = 0,
  }) : _fadeIn = Interval(enterBegin, enterEnd, curve: ZlMotion.fadeCurve),
       _moveIn = Interval(enterBegin, enterEnd, curve: ZlMotion.springSmooth),
       _out = Interval(0, exitEnd, curve: ZlMotion.fadeExitCurve);

  static final art = OnboardingBeat(enterBegin: 0.14, enterEnd: 0.8, exitEnd: 0.5, enterDrop: 0.06, exitDrop: 0.04);
  static final title = OnboardingBeat(enterBegin: 0.34, enterEnd: 0.84, exitEnd: 0.4, rise: 10, lift: 6);
  static final body = OnboardingBeat(enterBegin: 0.44, enterEnd: 1, exitEnd: 0.35, rise: 12, lift: 6);

  final double rise;
  final double lift;
  final double enterDrop;
  final double exitDrop;
  final Interval _fadeIn;
  final Interval _moveIn;
  final Interval _out;

  OnboardingPose pose(double progress, {required bool isEntering}) {
    if (isEntering) {
      final move = _moveIn.transform(progress);
      return (opacity: _fadeIn.transform(progress), scale: 1 - enterDrop * (1 - move), dy: rise * (1 - move));
    }
    final gone = _out.transform(1 - progress);
    return (opacity: 1 - gone, scale: 1 - exitDrop * gone, dy: -lift * gone);
  }
}

class OnboardingBeatLayer extends StatelessWidget {
  const OnboardingBeatLayer({
    super.key,
    required this.beat,
    required this.progress,
    required this.isEntering,
    required this.child,
  });

  final OnboardingBeat beat;
  final Animation<double> progress;
  final bool isEntering;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isStill = context.reducesMotion;
    return AnimatedBuilder(
      animation: progress,
      child: RepaintBoundary(child: child),
      builder: (context, child) {
        if (isStill) return Opacity(opacity: progress.value, alwaysIncludeSemantics: true, child: child);
        final pose = beat.pose(progress.value, isEntering: isEntering);
        return Opacity(
          opacity: pose.opacity,
          alwaysIncludeSemantics: true,
          child: Transform(
            transform: Matrix4.diagonal3Values(pose.scale, pose.scale, 1)..setTranslationRaw(0, pose.dy, 0),
            alignment: Alignment.center,
            child: child,
          ),
        );
      },
    );
  }
}
