import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:zolan/core/router/route_depth.dart';
import 'package:zolan/design/motion/zl_motion.dart';

typedef ZlTapCallback = FutureOr<void> Function();

typedef ZlAsyncTapBuilder = Widget Function(BuildContext context, bool isBusy, VoidCallback? onTap);

class ZlAsyncTap extends StatefulWidget {
  const ZlAsyncTap({
    super.key,
    required this.onTap,
    required this.builder,
    this.graceDelay = ZlMotion.loaderGrace,
  });

  final ZlTapCallback? onTap;
  final Duration graceDelay;
  final ZlAsyncTapBuilder builder;

  @override
  State<ZlAsyncTap> createState() => _ZlAsyncTapState();
}

class _ZlAsyncTapState extends State<ZlAsyncTap> {
  bool _isInFlight = false;
  bool _isGraceOver = false;
  bool _isBusy = false;
  Timer? _grace;
  ModalRoute<dynamic>? _route;

  int _tapDepth = 0;

  bool get _isCovered => _route?.isCurrent == false || RouteDepthObserver.depth > _tapDepth;

  @override
  void dispose() {
    _grace?.cancel();
    super.dispose();
  }

  Future<void> _run(ZlTapCallback onTap) async {
    if (_isInFlight || _route?.isCurrent == false) return;
    _tapDepth = RouteDepthObserver.depth;
    final result = onTap();
    if (result is! Future) return;
    _isInFlight = true;
    _isGraceOver = false;
    if (widget.graceDelay == Duration.zero) {
      _isGraceOver = true;
      _syncBusy();
    } else {
      _grace = Timer(widget.graceDelay, () {
        _isGraceOver = true;
        _syncBusy();
      });
    }
    _watch();
    try {
      await result;
    } finally {
      _settle();
    }
  }

  void _syncBusy() {
    if (!mounted) return;
    final shouldShow = _isInFlight && _isGraceOver && !_isCovered;
    if (shouldShow != _isBusy) setState(() => _isBusy = shouldShow);
  }

  void _watch() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isInFlight) return;
      _syncBusy();
      _watch();
    });
  }

  void _settle() {
    _grace?.cancel();
    _isInFlight = false;
    _syncBusy();
  }

  @override
  Widget build(BuildContext context) {
    _route = ModalRoute.of(context);
    final onTap = widget.onTap;
    return widget.builder(context, _isBusy, onTap == null ? null : () => _run(onTap));
  }
}
