import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class SignupShake extends StatefulWidget {
  const SignupShake({super.key, required this.signal, required this.child});

  final int signal;
  final Widget child;

  @override
  State<SignupShake> createState() => _SignupShakeState();
}

class _SignupShakeState extends State<SignupShake> with SingleTickerProviderStateMixin {
  static const double _amplitude = 10;
  static const double _swings = 4;

  late final AnimationController _shake = AnimationController(vsync: this, duration: ZlMotion.morph);

  @override
  void didUpdateWidget(SignupShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.signal == oldWidget.signal) return;
    ZlHaptics.error();
    if (!context.reducesMotion) _shake.forward(from: 0);
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shake,
      child: widget.child,
      builder: (context, child) {
        final wobble = math.sin(_shake.value * _swings * math.pi) * (1 - _shake.value) * _amplitude;
        return Transform.translate(offset: Offset(wobble, 0), child: child);
      },
    );
  }
}
