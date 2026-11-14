import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';

class ZlSwap extends StatelessWidget {
  const ZlSwap({
    super.key,
    required this.value,
    required this.child,
    this.alignment = Alignment.center,
    this.scaleFrom = 0.6,
  });

  final Object? value;
  final Widget child;
  final AlignmentGeometry alignment;
  final double scaleFrom;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: ZlMotion.of(context, ZlMotion.standard),
      reverseDuration: ZlMotion.of(context, ZlMotion.quick),
      switchInCurve: Curves.linear,
      switchOutCurve: Curves.linear,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation.drive(CurveTween(curve: ZlMotion.fadeCurve)),
        child: ScaleTransition(
          scale: animation.drive(CurveTween(curve: ZlMotion.springSnappy)).drive(Tween(begin: scaleFrom, end: 1.0)),
          child: child,
        ),
      ),
      layoutBuilder: (current, previous) => Stack(alignment: alignment, children: [...previous, ?current]),
      child: KeyedSubtree(key: ValueKey(value), child: child),
    );
  }
}
