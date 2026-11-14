import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

typedef ZlStepPose = ({double opacity, double scale});

abstract final class ZlStepTransition {
  static const double enterScaleFrom = 0.94;
  static const double exitScaleTo = 0.96;

  static final Interval _fadeIn = Interval(0.14, 0.8, curve: ZlMotion.fadeCurve);
  static final Interval _scaleIn = Interval(0.14, 0.8, curve: ZlMotion.springSmooth);
  static final Interval _out = Interval(0, 0.5, curve: ZlMotion.fadeExitCurve);

  static Duration duration(BuildContext context) => context.reducesMotion ? ZlMotion.quick : ZlMotion.stepChange;

  static ZlStepPose pose(double progress, {required bool isEntering}) {
    if (isEntering) {
      final scale = _scaleIn.transform(progress);
      return (opacity: _fadeIn.transform(progress), scale: enterScaleFrom + (1 - enterScaleFrom) * scale);
    }
    final gone = _out.transform(1 - progress);
    return (opacity: 1 - gone, scale: 1 - (1 - exitScaleTo) * gone);
  }

  static ZlStepPose following(double closeness) {
    final held = closeness.clamp(0.0, 1.0);
    return (opacity: held, scale: enterScaleFrom + (1 - enterScaleFrom) * held);
  }
}

class ZlStepLayer extends StatelessWidget {
  const ZlStepLayer({super.key, required this.progress, required this.isEntering, required this.child});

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
        final pose = ZlStepTransition.pose(progress.value, isEntering: isEntering);
        return Opacity(
          opacity: pose.opacity,
          alwaysIncludeSemantics: true,
          child: Transform.scale(scale: pose.scale, child: child),
        );
      },
    );
  }
}

class ZlStepPage extends StatelessWidget {
  const ZlStepPage({super.key, required this.controller, required this.index, required this.child});

  final PageController controller;
  final int index;
  final Widget child;

  double get _page {
    final isReady = controller.hasClients && controller.position.haveDimensions;
    return (isReady ? controller.page : null) ?? controller.initialPage.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    if (context.reducesMotion) return child;
    return AnimatedBuilder(
      animation: controller,
      child: RepaintBoundary(child: child),
      builder: (context, child) {
        final pose = ZlStepTransition.following(1 - (index - _page).abs());
        return Opacity(
          opacity: pose.opacity,
          alwaysIncludeSemantics: true,
          child: Transform.scale(scale: pose.scale, child: child),
        );
      },
    );
  }
}
