import 'dart:async';

import 'package:flutter/widgets.dart';

class ZlClock extends StatefulWidget {
  const ZlClock({super.key, required this.until, required this.builder, this.onEnd});

  final DateTime until;
  final VoidCallback? onEnd;
  final Widget Function(BuildContext context, Duration left) builder;

  static int wholeSeconds(Duration left) => (left.inMilliseconds + 999) ~/ 1000;

  @override
  State<ZlClock> createState() => _ZlClockState();
}

class _ZlClockState extends State<ZlClock> with WidgetsBindingObserver {
  Timer? _timer;
  bool _isCounting = false;

  Duration get _left {
    final left = widget.until.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  void _start() {
    _timer?.cancel();
    _isCounting = _left > Duration.zero;
    _schedule();
  }

  void _schedule() {
    final left = _left;
    if (left == Duration.zero) return;
    final untilNextSecond = left.inMilliseconds % 1000;
    _timer = Timer(Duration(milliseconds: untilNextSecond == 0 ? 1000 : untilNextSecond), _tick);
  }

  void _tick() {
    if (!mounted) return;
    setState(() {});
    if (_left > Duration.zero) {
      _schedule();
      return;
    }
    if (_isCounting) widget.onEnd?.call();
    _isCounting = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    _timer?.cancel();
    _tick();
  }

  @override
  void didUpdateWidget(ZlClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.until != widget.until) _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _left);
}
