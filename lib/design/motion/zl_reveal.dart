import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';

class ZlReveal extends StatelessWidget {
  const ZlReveal({
    super.key,
    required this.isVisible,
    required this.child,
    this.duration = ZlMotion.morph,
    this.reverseDuration = ZlMotion.standard,
    this.exitCurve = ZlMotion.fadeExitCurve,
  });

  final bool isVisible;
  final Widget child;
  final Duration duration;
  final Duration reverseDuration;
  final Curve exitCurve;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: ZlMotion.of(context, duration),
      reverseDuration: ZlMotion.of(context, reverseDuration),
      switchInCurve: ZlMotion.springSmooth,
      switchOutCurve: exitCurve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: _ZlRevealSize(animation: animation, child: child),
      ),
      layoutBuilder: (current, previous) =>
          Stack(alignment: Alignment.topCenter, clipBehavior: Clip.none, children: [...previous, ?current]),
      child: isVisible ? child : const SizedBox(width: double.infinity),
    );
  }
}

class _ZlRevealSize extends StatelessWidget {
  const _ZlRevealSize({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) => ClipRect(
        clipBehavior: animation.isCompleted ? Clip.none : Clip.hardEdge,
        child: Align(alignment: Alignment.topCenter, heightFactor: math.max(animation.value, 0.0), child: child),
      ),
    );
  }
}
