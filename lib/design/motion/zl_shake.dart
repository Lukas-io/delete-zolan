import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlShake extends StatefulWidget {
  const ZlShake({super.key, required this.signal, required this.child});

  final int signal;
  final Widget child;

  @override
  State<ZlShake> createState() => _ZlShakeState();
}

class _ZlShakeState extends State<ZlShake> with SingleTickerProviderStateMixin {
  static const double _amplitude = 10;
  static const double _swings = 4;

  late final AnimationController _controller = AnimationController(vsync: this, duration: ZlMotion.morph);

  @override
  void didUpdateWidget(ZlShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.signal == oldWidget.signal) return;
    ZlHaptics.error();
    if (!context.reducesMotion) _controller.forward(from: 0);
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
      builder: (context, child) {
        final wobble = math.sin(_controller.value * _swings * math.pi) * (1 - _controller.value) * _amplitude;
        return Transform.translate(offset: Offset(wobble, 0), child: child);
      },
    );
  }
}
