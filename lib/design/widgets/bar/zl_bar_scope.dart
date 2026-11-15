import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/widgets/bar/zl_bar_motion.dart';

bool get _isBuildingFrame => SchedulerBinding.instance.schedulerPhase == SchedulerPhase.persistentCallbacks;

void zlRunOutsideFrame(VoidCallback action) {
  if (!_isBuildingFrame) {
    action();
    return;
  }
  SchedulerBinding.instance.addPostFrameCallback((_) => action());
}

@immutable
class ZlLargeTitleGeometry {
  const ZlLargeTitleGeometry({
    required this.top,
    required this.height,
    required this.barBottom,
    required this.inlineText,
  });

  final double top;
  final double height;
  final double barBottom;
  final String inlineText;

  double get swapOffset => top + height - barBottom - ZlBarMotion.swapLead;

  @override
  bool operator ==(Object other) =>
      other is ZlLargeTitleGeometry &&
      other.top == top &&
      other.height == height &&
      other.barBottom == barBottom &&
      other.inlineText == inlineText;

  @override
  int get hashCode => Object.hash(top, height, barBottom, inlineText);
}

class ZlBarController {
  final ValueNotifier<double> _reveal = ValueNotifier(0);
  final ValueNotifier<double> _pixels = ValueNotifier(0);
  final ValueNotifier<bool> _isInline = ValueNotifier(false);
  final ValueNotifier<double> _overscroll = ValueNotifier(0);
  final ValueNotifier<String?> _inlineText = ValueNotifier(null);

  Object? _owner;
  ScrollPosition? _position;
  ZlLargeTitleGeometry? _geometry;
  bool _isInlineInstant = false;
  bool _isDisposed = false;

  ValueListenable<double> get reveal => _reveal;

  ValueListenable<double> get pixels => _pixels;

  ValueListenable<bool> get isInline => _isInline;

  ValueListenable<double> get overscroll => _overscroll;

  ValueListenable<String?> get inlineText => _inlineText;

  bool get isInlineInstant => _isInlineInstant;

  bool get hasTitle => _owner != null;

  void attach(Object owner, ZlLargeTitleGeometry geometry, ScrollPosition position) {
    if (_isDisposed) return;
    final isNewBinding = _owner != owner || _position != position;
    if (!isNewBinding && _geometry == geometry) return;
    _owner = owner;
    _geometry = geometry;
    if (_position != position) {
      _position?.removeListener(_sync);
      _position = position..addListener(_sync);
    }
    _inlineText.value = geometry.inlineText;
    _sync(isInstant: isNewBinding);
  }

  void release(Object owner) {
    if (_owner != owner) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (_isDisposed || _owner != owner) return;
      if (_position?.context.notificationContext?.mounted ?? false) return;
      _clear();
    });
  }

  void trackFallback(ScrollMetrics metrics) {
    if (_isDisposed || hasTitle) return;
    final pixels = math.max(0.0, metrics.extentBefore);
    zlRunOutsideFrame(() {
      if (_isDisposed || hasTitle) return;
      _pixels.value = pixels;
      _reveal.value = ZlBarMotion.revealFor(pixels);
      final swap = ZlBarMotion.fallbackSwapOffset;
      _isInline.value = _isInline.value ? pixels >= swap - ZlBarMotion.swapHysteresis : pixels >= swap;
    });
  }

  void dispose() {
    _isDisposed = true;
    _position?.removeListener(_sync);
    _reveal.dispose();
    _pixels.dispose();
    _isInline.dispose();
    _overscroll.dispose();
    _inlineText.dispose();
  }

  void _sync({bool isInstant = false}) {
    final position = _position;
    final geometry = _geometry;
    if (position == null || geometry == null || !position.hasPixels) return;
    final pixels = position.pixels;
    _pixels.value = math.max(0.0, pixels);
    _reveal.value = ZlBarMotion.revealFor(pixels);
    _overscroll.value = math.max(0, position.minScrollExtent - pixels);
    final isInline = _isInline.value
        ? pixels >= geometry.swapOffset - ZlBarMotion.swapHysteresis
        : pixels >= geometry.swapOffset;
    if (isInline == _isInline.value) return;
    _isInlineInstant = isInstant;
    _isInline.value = isInline;
    _isInlineInstant = false;
  }

  void _clear() {
    _position?.removeListener(_sync);
    _position = null;
    _geometry = null;
    _owner = null;
    _isInlineInstant = true;
    _isInline.value = false;
    _isInlineInstant = false;
    _reveal.value = 0;
    _pixels.value = 0;
    _overscroll.value = 0;
    _inlineText.value = null;
  }
}

class ZlTabScrollRegistry {
  final Map<Object, ({BuildContext context, ModalRoute<Object?>? route, ScrollController? controller})> _entries = {};

  void register(Object owner, BuildContext context, ModalRoute<Object?>? route, ScrollController? controller) {
    _entries[owner] = (context: context, route: route, controller: controller);
  }

  void unregister(Object owner) => _entries.remove(owner);

  bool scrollActiveRootToTop() {
    for (final entry in _entries.values) {
      final route = entry.route;
      if (!entry.context.mounted || route == null || !route.isFirst || !route.isCurrent) continue;
      if (!TickerMode.getValuesNotifier(entry.context).value.enabled) continue;
      final controller = entry.controller;
      if (controller != null && controller.hasClients && controller.offset > 0) {
        final duration = ZlMotion.of(entry.context, ZlMotion.morph);
        if (duration == Duration.zero) {
          controller.jumpTo(0);
        } else {
          controller.animateTo(0, duration: duration, curve: ZlMotion.glideCurve);
        }
      }
      return true;
    }
    return false;
  }
}

class ZlBarScope extends StatefulWidget {
  const ZlBarScope({super.key, this.hasBar = true, required this.child});

  final bool hasBar;
  final Widget child;

  static ZlBarController? maybeOf(BuildContext context) {
    return context.getInheritedWidgetOfExactType<_ZlBarScopeData>()?.controller;
  }

  @override
  State<ZlBarScope> createState() => _ZlBarScopeState();
}

class _ZlBarScopeState extends State<ZlBarScope> {
  final ZlBarController _controller = ZlBarController();
  ZlTabScrollRegistry? _registry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _registry?.unregister(this);
    _registry = context.getInheritedWidgetOfExactType<ZlBottomBarScope>()?.registry;
    _registry?.register(this, context, ModalRoute.of(context), PrimaryScrollController.maybeOf(context));
  }

  @override
  void dispose() {
    _registry?.unregister(this);
    _controller.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _controller.trackFallback(notification.metrics);
    }
    return false;
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0 && notification.metrics.axis == Axis.vertical) {
      _controller.trackFallback(notification.metrics);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return _ZlBarScopeData(
      controller: _controller,
      hasBar: widget.hasBar,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _onMetrics,
        child: NotificationListener<ScrollNotification>(onNotification: _onScroll, child: widget.child),
      ),
    );
  }
}

class _ZlBarScopeData extends InheritedWidget {
  const _ZlBarScopeData({required this.controller, required this.hasBar, required super.child});

  final ZlBarController controller;
  final bool hasBar;

  @override
  bool updateShouldNotify(_ZlBarScopeData oldWidget) =>
      controller != oldWidget.controller || hasBar != oldWidget.hasBar;
}

class ZlBottomBarScope extends InheritedWidget {
  const ZlBottomBarScope({super.key, required this.inset, this.registry, required super.child});

  final double inset;
  final ZlTabScrollRegistry? registry;

  static double insetOf(BuildContext context) {
    final inset = context.dependOnInheritedWidgetOfExactType<ZlBottomBarScope>()?.inset ?? 0;
    return math.max(0.0, inset - MediaQuery.viewInsetsOf(context).bottom);
  }

  @override
  bool updateShouldNotify(ZlBottomBarScope oldWidget) => inset != oldWidget.inset || registry != oldWidget.registry;
}
