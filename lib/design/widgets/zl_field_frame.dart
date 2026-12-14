import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_reveal.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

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
    this.restingBorder,
    this.ringSpread = ZlSize.focusRing,
  });

  final Widget child;
  final bool isFocused;
  final bool hasError;
  final double radius;
  final double? height;
  final EdgeInsetsGeometry padding;
  final Color? focusBorder;
  final Color? restingBorder;
  final double ringSpread;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final border = hasError ? c.dangerAction : (isFocused ? (focusBorder ?? c.brandAccent) : (restingBorder ?? c.control));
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
        boxShadow: ring == null ? null : [BoxShadow(color: ring, spreadRadius: ringSpread)],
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

class ZlFieldHelper extends StatefulWidget {
  const ZlFieldHelper({
    super.key,
    this.helper,
    this.error,
    this.gap = 0,
    this.textAlign = TextAlign.start,
    this.warns = true,
  });

  final String? helper;
  final String? error;
  final double gap;
  final TextAlign textAlign;
  final bool warns;

  @override
  State<ZlFieldHelper> createState() => _ZlFieldHelperState();
}

class _ZlFieldHelperState extends State<ZlFieldHelper> {
  @override
  void didUpdateWidget(ZlFieldHelper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.warns && oldWidget.error == null && widget.error != null) ZlHaptics.warning();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.error ?? widget.helper;
    final c = context.colors;
    final isError = widget.error != null;
    return ZlReveal(
      isVisible: text != null,
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: EdgeInsets.only(top: widget.gap),
          child: Semantics(
            liveRegion: isError,
            child: Text(
              text ?? '',
              textAlign: widget.textAlign,
              style: context.type.small.copyWith(color: isError ? c.danger : c.inkSubtle),
            ),
          ),
        ),
      ),
    );
  }
}
