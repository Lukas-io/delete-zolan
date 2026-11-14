import 'package:flutter/material.dart';
import 'package:sprung/sprung.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlStepPager extends StatefulWidget {
  const ZlStepPager({super.key, required this.index, required this.child, this.onSettled});

  static const Duration duration = Duration(milliseconds: 700);
  static final Curve curve = Sprung(32);

  static const Interval _enter = Interval(0.3, 0.9, curve: ZlMotion.fadeCurve);
  static const Interval _exit = Interval(0.05, 0.5, curve: ZlMotion.fadeExitCurve);
  static const double _shift = -20;
  static const double _rise = 12;
  static const double _lift = 6;

  final int index;
  final Widget child;
  final VoidCallback? onSettled;

  @override
  State<ZlStepPager> createState() => _ZlStepPagerState();
}

class _ZlStepPagerState extends State<ZlStepPager> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this, value: 1);
  Widget? _outgoing;
  int _direction = 1;

  @override
  void didUpdateWidget(ZlStepPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _outgoing = oldWidget.child;
    _direction = widget.index > oldWidget.index ? 1 : -1;
    _turn.duration = context.reducesMotion ? ZlMotion.quick : ZlStepPager.duration;
    _turn.forward(from: 0).whenCompleteOrCancel(_settle);
  }

  void _settle() {
    if (!mounted || _turn.isAnimating) return;
    setState(() => _outgoing = null);
    widget.onSettled?.call();
  }

  @override
  void dispose() {
    _turn.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final outgoing = _outgoing;
    final isStill = context.reducesMotion;
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: _turn,
        builder: (context, _) {
          final travel = isStill ? _turn.value : ZlStepPager.curve.transform(_turn.value);
          final position = travel * _direction;
          return Stack(
            fit: StackFit.expand,
            children: [
              if (outgoing != null) _layer(outgoing, position, box.maxWidth, isStill, isLeaving: true),
              _layer(widget.child, position - _direction, box.maxWidth, isStill, isLeaving: false),
            ],
          );
        },
      ),
    );
  }

  Widget _layer(Widget child, double offset, double width, bool isStill, {required bool isLeaving}) {
    final distance = offset.clamp(-1.0, 1.0);
    final presence = isStill
        ? 1 - distance.abs()
        : distance > 0
        ? 1 - ZlStepPager._exit.transform(distance)
        : ZlStepPager._enter.transform(1 + distance);
    final away = 1 - presence;
    final dx = isStill ? 0.0 : -distance * width + distance * ZlStepPager._shift;
    final dy = isStill ? 0.0 : (distance > 0 ? -away * ZlStepPager._lift : away * ZlStepPager._rise);
    return KeyedSubtree(
      key: child.key,
      child: IgnorePointer(
        ignoring: isLeaving,
        child: ExcludeSemantics(
          excluding: isLeaving,
          child: Opacity(
            opacity: presence,
            child: Transform.translate(
              offset: Offset(dx, dy),
              child: RepaintBoundary(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
