import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zolan/design/motion/zl_motion.dart';

class ZlGrace extends StatefulWidget {
  const ZlGrace({super.key, required this.isActive, required this.builder, this.delay = ZlMotion.loaderGrace});

  final bool isActive;
  final Duration delay;
  final Widget Function(BuildContext context, bool isShown) builder;

  @override
  State<ZlGrace> createState() => _ZlGraceState();
}

class _ZlGraceState extends State<ZlGrace> {
  Timer? _timer;
  bool _isShown = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _arm();
  }

  @override
  void didUpdateWidget(ZlGrace oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive == oldWidget.isActive) return;
    if (widget.isActive) {
      _arm();
    } else {
      _timer?.cancel();
      _isShown = false;
    }
  }

  void _arm() {
    _timer?.cancel();
    _timer = Timer(widget.delay, () {
      if (mounted) setState(() => _isShown = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _isShown);
}
