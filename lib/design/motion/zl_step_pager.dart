import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlPageTurn {
  const ZlPageTurn({
    required this.duration,
    required this.slide,
    required this.shift,
    required this.enter,
    required this.exit,
  });

  static const ZlPageTurn step = ZlPageTurn(
    duration: ZlMotion.morph,
    slide: ZlMotion.glideCurve,
    shift: 0.08,
    enter: Interval(0.3, 1, curve: ZlMotion.fadeCurve),
    exit: Interval(0, 0.3, curve: ZlMotion.fadeExitCurve),
  );

  final Duration duration;
  final Curve slide;
  final double shift;
  final Curve enter;
  final Curve exit;
}

class ZlStepPager extends StatefulWidget {
  const ZlStepPager({super.key, required this.index, required this.child, this.onSettled, this.turn = ZlPageTurn.step});

  final int index;
  final Widget child;
  final VoidCallback? onSettled;
  final ZlPageTurn turn;

  @override
  State<ZlStepPager> createState() => _ZlStepPagerState();
}

class _ZlStepPagerState extends State<ZlStepPager> with SingleTickerProviderStateMixin {
  late final AnimationController _turn = AnimationController(vsync: this, value: 1);
  Widget? _outgoing;
  Animation<double> _inFade = kAlwaysCompleteAnimation;
  Animation<double> _outFade = kAlwaysDismissedAnimation;
  Animation<Offset> _inSlide = const AlwaysStoppedAnimation(Offset.zero);
  Animation<Offset> _outSlide = const AlwaysStoppedAnimation(Offset.zero);

  @override
  void didUpdateWidget(ZlStepPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _outgoing = oldWidget.child;
    _prepare(direction: widget.index > oldWidget.index ? 1 : -1);
    _turn.forward(from: 0).whenCompleteOrCancel(_settle);
  }

  void _prepare({required int direction}) {
    final style = widget.turn;
    final isStill = context.reducesMotion;
    final shift = isStill ? 0.0 : style.shift * direction;
    final slide = CurvedAnimation(parent: _turn, curve: style.slide);
    _turn.duration = isStill ? ZlMotion.quick : style.duration;
    _inFade = CurvedAnimation(parent: _turn, curve: style.enter);
    _outFade = ReverseAnimation(CurvedAnimation(parent: _turn, curve: style.exit));
    _inSlide = Tween(begin: Offset(shift, 0), end: Offset.zero).animate(slide);
    _outSlide = Tween(begin: Offset.zero, end: Offset(-shift, 0)).animate(slide);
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
    return Stack(
      fit: StackFit.expand,
      children: [
        if (outgoing != null) _layer(outgoing, _outFade, _outSlide, isLeaving: true),
        _layer(widget.child, _inFade, _inSlide, isLeaving: false),
      ],
    );
  }

  Widget _layer(Widget child, Animation<double> fade, Animation<Offset> slide, {required bool isLeaving}) {
    return KeyedSubtree(
      key: child.key,
      child: IgnorePointer(
        ignoring: isLeaving,
        child: ExcludeSemantics(
          excluding: isLeaving,
          child: FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: slide,
              child: RepaintBoundary(child: child),
            ),
          ),
        ),
      ),
    );
  }
}
