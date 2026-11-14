import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_press_scale.dart';
import 'package:zolan/design/theme/zl_context.dart';

enum ZlPressFeedback { scale, tint, fade }

class ZlPressable extends StatefulWidget {
  const ZlPressable({
    super.key,
    required this.onTap,
    required this.child,
    this.onLongPress,
    this.feedback = ZlPressFeedback.scale,
    this.pressedScale = 0.97,
    this.semanticLabel,
  });

  const ZlPressable.row({super.key, required this.onTap, required this.child, this.onLongPress, this.semanticLabel})
    : feedback = ZlPressFeedback.tint,
      pressedScale = 1;

  const ZlPressable.text({super.key, required this.onTap, required this.child, this.onLongPress, this.semanticLabel})
    : feedback = ZlPressFeedback.fade,
      pressedScale = 1;

  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Widget child;
  final ZlPressFeedback feedback;
  final double pressedScale;
  final String? semanticLabel;

  @override
  State<ZlPressable> createState() => _ZlPressableState();
}

class _ZlPressableState extends State<ZlPressable> {
  static const double _fadedOpacity = 0.55;

  bool _isPressed = false;

  void _setPressed(bool value) {
    if (_isPressed != value) setState(() => _isPressed = value);
  }

  Widget _feedback(BuildContext context) {
    final release = ZlMotion.of(context, ZlMotion.quick);
    return switch (widget.feedback) {
      ZlPressFeedback.scale => ZlPressScale(
        isPressed: _isPressed,
        pressedScale: widget.pressedScale,
        child: widget.child,
      ),
      ZlPressFeedback.tint => AnimatedContainer(
        duration: _isPressed ? Duration.zero : release,
        curve: ZlMotion.fadeCurve,
        foregroundDecoration: BoxDecoration(color: _isPressed ? context.colors.ink.withValues(alpha: 0.05) : null),
        child: widget.child,
      ),
      ZlPressFeedback.fade => AnimatedOpacity(
        opacity: _isPressed ? _fadedOpacity : 1,
        duration: _isPressed ? Duration.zero : release,
        curve: ZlMotion.fadeCurve,
        child: widget.child,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: true,
      enabled: isEnabled,
      label: widget.semanticLabel,
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: isEnabled ? (_) => _setPressed(true) : null,
        onTapUp: isEnabled ? (_) => _setPressed(false) : null,
        onTapCancel: () => _setPressed(false),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: _feedback(context),
      ),
    );
  }
}
