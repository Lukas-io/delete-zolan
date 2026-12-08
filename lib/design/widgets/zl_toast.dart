import 'dart:async';

import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

enum ZlToastTone { success, danger }

class ZlToast extends StatelessWidget {
  const ZlToast({super.key, required this.message, this.tone = ZlToastTone.success});

  final String message;
  final ZlToastTone tone;

  static GlobalKey<NavigatorState>? _navigatorKey;
  static OverlayEntry? _current;
  static _ToastHostState? _host;
  static Timer? _timer;

  static void install(GlobalKey<NavigatorState> navigatorKey) => _navigatorKey = navigatorKey;

  static void success(String message) => show(message);

  static void error(String message) => show(message, tone: ZlToastTone.danger);

  static void show(
    String message, {
    ZlToastTone tone = ZlToastTone.success,
    Duration duration = const Duration(seconds: 3),
  }) {
    final overlay = _navigatorKey?.currentState?.overlay;
    if (overlay == null) return;
    tone == ZlToastTone.success ? ZlHaptics.success() : ZlHaptics.error();
    _timer?.cancel();
    _discard();
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (context) => _ToastHost(
        onGone: () => _discard(entry),
        child: ZlToast(message: message, tone: tone),
      ),
    );
    _current = entry;
    overlay.insert(entry);
    _timer = Timer(duration, hide);
  }

  static void hide() {
    _timer?.cancel();
    final host = _host;
    if (host == null) return _discard();
    host.dismiss();
  }

  static void _discard([OverlayEntry? entry]) {
    if (entry != null && entry != _current) return;
    _current?.remove();
    _current = null;
    _host = null;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final isSuccess = tone == ZlToastTone.success;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: ZlSize.toastHeight),
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s4, vertical: ZlSpace.s2),
        decoration: ShapeDecoration(color: isSuccess ? c.successStrong : c.dangerStrong, shape: const StadiumBorder()),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ZlIcon(isSuccess ? ZlIcons.checkCircle : ZlIcons.cancelCircle, size: ZlSize.iconField, color: c.onBrand),
            const SizedBox(width: ZlSpace.s1h),
            Flexible(
              child: Text(message, style: context.type.bodyMedium.copyWith(color: c.onBrand), maxLines: 2),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToastHost extends StatefulWidget {
  const _ToastHost({required this.child, required this.onGone});

  static const double _belowStatusBar = 16;

  final Widget child;
  final VoidCallback onGone;

  @override
  State<_ToastHost> createState() => _ToastHostState();
}

class _ToastHostState extends State<_ToastHost> with SingleTickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(vsync: this)..value = 0;
  late final CurvedAnimation _fade = CurvedAnimation(
    parent: _enter,
    curve: ZlMotion.fadeCurve,
    reverseCurve: ZlMotion.fadeExitCurve.flipped,
  );
  late final CurvedAnimation _spring = CurvedAnimation(parent: _enter, curve: ZlMotion.springSnappy);
  bool _isStarted = false;
  bool _isLeaving = false;

  void dismiss() {
    if (_isLeaving || !mounted) return;
    _isLeaving = true;
    _enter.reverse().whenComplete(widget.onGone);
  }

  @override
  void initState() {
    super.initState();
    ZlToast._host = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_isStarted) return;
    _isStarted = true;
    _enter.duration = ZlMotion.of(context, ZlMotion.morph);
    _enter.reverseDuration = ZlMotion.of(context, ZlMotion.quick);
    _enter.forward();
  }

  @override
  void dispose() {
    _fade.dispose();
    _spring.dispose();
    _enter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = context.reducesMotion
        ? const AlwaysStoppedAnimation(Offset.zero)
        : Tween(begin: const Offset(0, -0.4), end: Offset.zero).animate(_spring);
    final top = MediaQuery.viewPaddingOf(context).top + _ToastHost._belowStatusBar;
    return Positioned(
      left: ZlSpace.gutter,
      right: ZlSpace.gutter,
      top: top,
      child: Align(
        alignment: Alignment.topCenter,
        child: FadeTransition(
          opacity: _fade,
          child: SlideTransition(
            position: slide,
            child: Material(type: MaterialType.transparency, child: widget.child),
          ),
        ),
      ),
    );
  }
}
