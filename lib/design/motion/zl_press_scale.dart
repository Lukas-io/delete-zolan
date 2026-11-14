import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlPressScale extends StatelessWidget {
  const ZlPressScale({super.key, required this.isPressed, required this.child, this.pressedScale = 0.97});

  final bool isPressed;
  final double pressedScale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isPressed && !context.reducesMotion ? pressedScale : 1.0,
      duration: ZlMotion.of(context, isPressed ? ZlMotion.press : ZlMotion.elastic),
      curve: isPressed ? ZlMotion.fadeCurve : ZlMotion.springSnappy,
      child: child,
    );
  }
}
