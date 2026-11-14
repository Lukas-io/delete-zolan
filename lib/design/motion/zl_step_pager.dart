import 'package:flutter/material.dart';
import 'package:sprung/sprung.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlPageTurn {
  ZlPageTurn({
    required this.duration,
    required this.curve,
    required this.shift,
    this.scaleDrop = 0,
    this.rise = 0,
    this.lift = 0,
    this.enter = const Interval(0.05, 0.7, curve: ZlMotion.fadeCurve),
    this.exit = const Interval(0.2, 0.9, curve: ZlMotion.fadeExitCurve),
  });

  static final ZlPageTurn page = ZlPageTurn(
    duration: ZlMotion.pageTurn,
    curve: ZlMotion.pageTurnCurve,
    shift: 52,
    scaleDrop: 0.08,
  );

  static final ZlPageTurn step = ZlPageTurn(
    duration: const Duration(milliseconds: 700),
    curve: ZlMotion.pageTurnCurve,
    shift: -20,
    rise: 12,
    lift: 6,
    enter: const Interval(0.3, 0.9, curve: ZlMotion.fadeCurve),
    exit: const Interval(0.05, 0.5, curve: ZlMotion.fadeExitCurve),
  );

  static final ZlPageTurn gentle = ZlPageTurn(
    duration: const Duration(milliseconds: 700),
    curve: Sprung(30),
    shift: 24,
    scaleDrop: 0.04,
  );

  final Duration duration;
  final Curve curve;
  final double shift;
  final double scaleDrop;
  final double rise;
  final double lift;
  final Interval enter;
  final Interval exit;
}

class ZlStepPager extends StatefulWidget {
  const ZlStepPager({super.key, required this.index, required this.child, this.onSettled, this.turn});

  final int index;
  final Widget child;
  final VoidCallback? onSettled;
  final ZlPageTurn? turn;

  @override
  State<ZlStepPager> createState() => _ZlStepPagerState();
}

class _ZlStepPagerState extends State<ZlStepPager> with SingleTickerProviderStateMixin {
  ZlPageTurn get _style => widget.turn ?? ZlPageTurn.page;

  late final AnimationController _turn = AnimationController(vsync: this, value: 1);
  Widget? _outgoing;
  int _direction = 1;

  @override
  void didUpdateWidget(ZlStepPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _outgoing = oldWidget.child;
    _direction = widget.index > oldWidget.index ? 1 : -1;
    _turn.duration = context.reducesMotion ? ZlMotion.quick : _style.duration;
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
          final travel = isStill ? _turn.value : _style.curve.transform(_turn.value);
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
        ? 1 - _style.exit.transform(distance)
        : _style.enter.transform(1 + distance);
    final away = 1 - presence;
    final dx = isStill ? 0.0 : -distance * width + distance * _style.shift;
    final scale = isStill ? 1.0 : 1 - _style.scaleDrop * away;
    final dy = isStill ? 0.0 : (distance > 0 ? -away * _style.lift : away * _style.rise);
    return KeyedSubtree(
      key: child.key,
      child: IgnorePointer(
        ignoring: isLeaving,
        child: ExcludeSemantics(
          excluding: isLeaving,
          child: Opacity(
            opacity: presence,
            child: Transform(
              transform: Matrix4.diagonal3Values(scale, scale, 1)..setTranslationRaw(dx, dy, 0),
              alignment: Alignment.center,
              child: RepaintBoundary(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
