import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';

class ZlPresence extends StatefulWidget {
  const ZlPresence({super.key, required this.isVisible, required this.child, this.axis = Axis.horizontal});

  final bool isVisible;
  final Widget child;
  final Axis axis;

  @override
  State<ZlPresence> createState() => _ZlPresenceState();
}

class _ZlPresenceState extends State<ZlPresence> with SingleTickerProviderStateMixin {
  static const double _scaleFrom = 0.8;

  late final AnimationController _controller = AnimationController(vsync: this, value: widget.isVisible ? 1 : 0);

  @override
  void didUpdateWidget(ZlPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible != oldWidget.isVisible) _run();
  }

  void _run() {
    final target = widget.isVisible ? 1.0 : 0.0;
    final base = widget.isVisible ? ZlMotion.standard : ZlMotion.quick;
    final duration = ZlMotion.of(context, base) * (target - _controller.value).abs();
    if (duration == Duration.zero) {
      _controller.value = target;
      return;
    }
    _controller.animateTo(
      target,
      duration: duration,
      curve: widget.isVisible ? ZlMotion.springSnappy : ZlMotion.fadeExitCurve,
    );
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
        final value = _controller.value;
        if (value == 0) return const SizedBox.shrink();
        final isHorizontal = widget.axis == Axis.horizontal;
        return ClipRect(
          child: Align(
            alignment: Alignment.center,
            widthFactor: isHorizontal ? value : null,
            heightFactor: isHorizontal ? null : value,
            child: Opacity(
              opacity: value,
              child: Transform.scale(scale: _scaleFrom + (1 - _scaleFrom) * value, child: child),
            ),
          ),
        );
      },
    );
  }
}
