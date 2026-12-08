import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';

class ZlMorph extends StatelessWidget {
  const ZlMorph({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
    this.clipBehavior = Clip.none,
    this.duration = ZlMotion.morph,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: ZlMotion.of(context, duration),
      curve: ZlMotion.springSmooth,
      alignment: alignment,
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}
