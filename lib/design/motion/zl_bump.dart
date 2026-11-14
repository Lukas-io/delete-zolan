import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlBump extends StatefulWidget {
  const ZlBump({super.key, required this.trigger, required this.child, this.wiggle = true});

  final Object? trigger;
  final Widget child;
  final bool wiggle;

  @override
  State<ZlBump> createState() => _ZlBumpState();
}

class _ZlBumpState extends State<ZlBump> with SingleTickerProviderStateMixin {
  static const double _tilt = 6 * math.pi / 180;

  late final AnimationController _controller = AnimationController(vsync: this, duration: ZlMotion.bump);

  late final Animation<double> _scale = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.18).chain(CurveTween(curve: Curves.easeOut)), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.18, end: 0.96).chain(CurveTween(curve: Curves.easeInOut)), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 0.96, end: 1.0).chain(CurveTween(curve: Curves.easeOut)), weight: 35),
  ]).animate(_controller);

  late final Animation<double> _turn = TweenSequence([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: -_tilt), weight: 20),
    TweenSequenceItem(
      tween: Tween(begin: -_tilt, end: _tilt),
      weight: 30,
    ),
    TweenSequenceItem(
      tween: Tween(begin: _tilt, end: -_tilt / 2),
      weight: 25,
    ),
    TweenSequenceItem(tween: Tween(begin: -_tilt / 2, end: 0.0), weight: 25),
  ]).chain(CurveTween(curve: Curves.easeInOut)).animate(_controller);

  @override
  void didUpdateWidget(ZlBump oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trigger == widget.trigger || context.reducesMotion) return;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Transform.rotate(
        angle: widget.wiggle ? _turn.value : 0,
        child: Transform.scale(scale: _scale.value, child: child),
      ),
    );
  }
}
