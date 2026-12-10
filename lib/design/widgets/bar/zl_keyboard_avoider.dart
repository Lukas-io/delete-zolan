import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlKeyboardAvoider extends StatefulWidget {
  const ZlKeyboardAvoider({super.key, required this.child});

  final Widget child;

  @override
  State<ZlKeyboardAvoider> createState() => _ZlKeyboardAvoiderState();
}

class _ZlKeyboardAvoiderState extends State<ZlKeyboardAvoider> with SingleTickerProviderStateMixin {
  static const Duration _close = Duration(milliseconds: 250);

  late final AnimationController _closing = AnimationController(vsync: this, duration: _close, value: 1);
  late final Animation<double> _eased = CurvedAnimation(parent: _closing, curve: ZlMotion.glideCurve);
  double _from = 0;
  double _to = 0;

  double get _current => lerpDouble(_from, _to, _eased.value)!;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final target = MediaQuery.viewInsetsOf(context).bottom;
    if (target == _to) return;
    final current = _current;
    if (target < current && !context.reducesMotion) {
      _from = current;
      _to = target;
      _closing.forward(from: 0);
      return;
    }
    _from = target;
    _to = target;
    _closing.value = 1;
  }

  @override
  void dispose() {
    _closing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.removeViewInsets(
      context: context,
      removeBottom: true,
      child: AnimatedBuilder(
        animation: _closing,
        child: widget.child,
        builder: (context, child) => Padding(
          padding: EdgeInsets.only(bottom: _current),
          child: child,
        ),
      ),
    );
  }
}
