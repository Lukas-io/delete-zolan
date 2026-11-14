import 'package:flutter/widgets.dart';
import 'package:zolan/design/motion/zl_motion.dart';

class ZlSliverFadeIn extends StatefulWidget {
  const ZlSliverFadeIn({super.key, required this.sliver});

  final Widget sliver;

  @override
  State<ZlSliverFadeIn> createState() => _ZlSliverFadeInState();
}

class _ZlSliverFadeInState extends State<ZlSliverFadeIn> with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(vsync: this);
  late final Animation<double> _opacity = CurvedAnimation(parent: _fade, curve: Curves.easeInOut);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_fade.isAnimating || _fade.value > 0) return;
    _fade.duration = ZlMotion.of(context, ZlMotion.handoff);
    _fade.forward();
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SliverFadeTransition(opacity: _opacity, sliver: widget.sliver);
}
