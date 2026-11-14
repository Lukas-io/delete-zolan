import 'package:flutter/widgets.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';

class ZlListReveal extends StatefulWidget {
  const ZlListReveal({super.key, required this.isReady, required this.child});

  final bool isReady;
  final Widget child;

  @override
  State<ZlListReveal> createState() => _ZlListRevealState();
}

class _ZlListRevealState extends State<ZlListReveal> with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(vsync: this, value: widget.isReady ? 1 : 0);

  @override
  void didUpdateWidget(ZlListReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isReady == oldWidget.isReady) return;
    final duration = ZlMotion.of(context, ZlMotion.standard);
    if (!widget.isReady || duration == Duration.zero) {
      _fade.value = widget.isReady ? 1 : 0;
      return;
    }
    _fade.animateTo(1, duration: duration, curve: ZlMotion.fadeCurve);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      children: [
        FadeTransition(
          opacity: _fade,
          child: IgnorePointer(ignoring: !widget.isReady, child: widget.child),
        ),
        if (!widget.isReady) const Positioned.fill(child: IgnorePointer(child: ZlContentSpinner(size: 24))),
      ],
    );
  }
}

class ZlAppear extends StatefulWidget {
  const ZlAppear({super.key, required this.child, this.isActive = true}) : isSliver = false;

  const ZlAppear.sliver({super.key, required this.child, this.isActive = true}) : isSliver = true;

  final Widget child;
  final bool isActive;
  final bool isSliver;

  @override
  State<ZlAppear> createState() => _ZlAppearState();
}

class _ZlAppearState extends State<ZlAppear> with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(vsync: this, value: widget.isActive ? 0 : 1);
  late final Animation<double> _opacity = CurvedAnimation(parent: _fade, curve: ZlMotion.fadeCurve);
  bool _isStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isStarted) return;
    _isStarted = true;
    final duration = ZlMotion.of(context, ZlMotion.appear);
    if (!widget.isActive || duration == Duration.zero) {
      _fade.value = 1;
      return;
    }
    _fade.animateTo(1, duration: duration);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isSliver) return SliverFadeTransition(opacity: _opacity, sliver: widget.child);
    return FadeTransition(opacity: _opacity, child: widget.child);
  }
}
