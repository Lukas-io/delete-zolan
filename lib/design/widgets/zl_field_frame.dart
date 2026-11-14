import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlFieldFrame extends StatelessWidget {
  const ZlFieldFrame({
    super.key,
    required this.child,
    this.isFocused = false,
    this.hasError = false,
    this.radius = 12,
    this.height,
    this.padding = const EdgeInsets.all(12),
    this.focusBorder,
  });

  final Widget child;
  final bool isFocused;
  final bool hasError;
  final double radius;
  final double? height;
  final EdgeInsetsGeometry padding;
  final Color? focusBorder;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final border = hasError ? c.dangerAction : (isFocused ? (focusBorder ?? c.brandAccent) : c.line);
    final ring = hasError ? c.dangerRing : (isFocused ? c.brandRing : null);
    return AnimatedContainer(
      duration: ZlMotion.of(context, ZlMotion.quick),
      curve: ZlMotion.fadeCurve,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: c.surface1,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
        boxShadow: ring == null ? null : [BoxShadow(color: ring, spreadRadius: 2)],
      ),
      child: child,
    );
  }
}

class ZlFieldLabel extends StatelessWidget {
  const ZlFieldLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: context.type.bodyMedium);
}

class ZlFieldHelper extends StatelessWidget {
  const ZlFieldHelper({super.key, this.helper, this.error});

  final String? helper;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final text = error ?? helper;
    if (text == null) return const SizedBox.shrink();
    final c = context.colors;
    return Semantics(
      liveRegion: error != null,
      child: Text(text, style: context.type.small.copyWith(color: error != null ? c.dangerAction : c.inkSubtle)),
    );
  }
}
