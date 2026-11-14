import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlPulse extends StatefulWidget {
  const ZlPulse({super.key, required this.child, this.minOpacity = 0.3});

  final Widget child;
  final double minOpacity;

  @override
  State<ZlPulse> createState() => _ZlPulseState();
}

class _ZlPulseState extends State<ZlPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: ZlMotion.pulse);
  late final Animation<double> _opacity = _controller
      .drive(CurveTween(curve: Curves.easeInOut))
      .drive(Tween(begin: 1.0, end: widget.minOpacity));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reducesMotion) {
      _controller.stop();
      _controller.value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(opacity: _opacity, child: widget.child);
}
