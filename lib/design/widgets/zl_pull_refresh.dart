import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter/scheduler.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlPullRefresh extends StatelessWidget {
  const ZlPullRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  static bool _isCupertino(BuildContext context) => switch (Theme.of(context).platform) {
    TargetPlatform.iOS || TargetPlatform.macOS => true,
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    if (_isCupertino(context)) return _CupertinoPullRefresh(onRefresh: onRefresh, child: child);
    return RefreshIndicator.adaptive(
      color: context.colors.brand,
      backgroundColor: context.colors.surface1,
      onRefresh: () {
        ZlHaptics.thresholdCrossed();
        return onRefresh();
      },
      child: child,
    );
  }
}

enum _RefreshPhase { idle, pulling, refreshing, leaving }

class _CupertinoPullRefresh extends StatefulWidget {
  const _CupertinoPullRefresh({required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<_CupertinoPullRefresh> createState() => _CupertinoPullRefreshState();
}

class _CupertinoPullRefreshState extends State<_CupertinoPullRefresh> {
  static const double _triggerDistance = 100;
  static const double _holdExtent = 60;
  static const double _indicatorRadius = 14;
  static const double _indicatorMargin = 16;
  static const double _revealFraction = 0.35;
  static const double _closedTolerance = 0.5;

  final ValueNotifier<double> _hold = ValueNotifier(0);
  final ValueNotifier<double> _extent = ValueNotifier(0);
  late _HoldPhysics _physics;
  ScrollableState? _scrollable;
  _RefreshPhase _phase = _RefreshPhase.idle;
  bool _isArmed = false;
  bool _isDragging = false;

  bool get _isBusy => _phase == _RefreshPhase.refreshing || _phase == _RefreshPhase.leaving;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _physics = _HoldPhysics(
      hold: _hold,
      parent: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
    );
  }

  @override
  void dispose() {
    _hold.dispose();
    _extent.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) return false;
    if (notification.context case final context?) _scrollable = Scrollable.maybeOf(context);
    final metrics = notification.metrics;
    final pull = math.max(0.0, metrics.minScrollExtent - metrics.pixels);
    _runOutsideFrame(() {
      if (mounted) _extent.value = pull;
    });
    if (notification is ScrollStartNotification) _isDragging = notification.dragDetails != null;
    if (notification is ScrollEndNotification) _isDragging = false;
    if (_phase == _RefreshPhase.leaving) {
      _settleLeaving(pull, isEnd: notification is ScrollEndNotification);
      return false;
    }
    if (_isBusy) return false;
    switch (notification) {
      case ScrollUpdateNotification() || OverscrollNotification():
        _track(pull);
      case UserScrollNotification(direction: ScrollDirection.idle):
        _release();
      case ScrollEndNotification():
        _release();
      default:
        break;
    }
    return false;
  }

  void _track(double pull) {
    final wasArmed = _isArmed;
    _isArmed = pull >= _triggerDistance;
    _hold.value = _isArmed ? _holdExtent : 0;
    if (_isArmed && !wasArmed && _isDragging) ZlHaptics.thresholdCrossed();
    final phase = pull > 0 ? _RefreshPhase.pulling : _RefreshPhase.idle;
    if (phase == _phase) return;
    _runOutsideFrame(() {
      if (mounted && !_isBusy) setState(() => _phase = phase);
    });
  }

  void _release() {
    if (_phase != _RefreshPhase.pulling) return;
    final isArmed = _isArmed;
    _isArmed = false;
    if (isArmed) {
      _refresh();
    } else {
      _hold.value = 0;
      _runOutsideFrame(() {
        if (mounted && _phase == _RefreshPhase.pulling) setState(() => _phase = _RefreshPhase.idle);
      });
    }
  }

  Future<void> _refresh() async {
    _runOutsideFrame(() {
      if (mounted) setState(() => _phase = _RefreshPhase.refreshing);
    });
    try {
      await Future.wait([widget.onRefresh(), Future<void>.delayed(ZlMotion.of(context, ZlMotion.refreshMinimum))]);
    } finally {
      if (mounted) await _leave();
    }
  }

  Future<void> _leave() async {
    _hold.value = 0;
    setState(() => _phase = _RefreshPhase.leaving);
    if (_scrollable?.position case final ScrollPositionWithSingleContext position when !_isDragging) {
      position.goBallistic(0);
    }
    await Future<void>.delayed(ZlMotion.of(context, ZlMotion.standard));
    if (mounted && _phase == _RefreshPhase.leaving) _settleLeaving(_extent.value, isEnd: false);
  }

  void _settleLeaving(double pull, {required bool isEnd}) {
    if (pull > _closedTolerance && !isEnd) return;
    if (!mounted || _phase != _RefreshPhase.leaving) return;
    _runOutsideFrame(() {
      if (mounted && _phase == _RefreshPhase.leaving) setState(() => _phase = _RefreshPhase.idle);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(physics: _physics),
          child: NotificationListener<ScrollNotification>(onNotification: _onScroll, child: widget.child),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: IgnorePointer(
            child: ValueListenableBuilder<double>(
              valueListenable: _extent,
              builder: (context, extent, _) => _GapIndicator(
                extent: extent,
                isSpinning: _isBusy,
                triggerDistance: _triggerDistance,
                radius: _indicatorRadius,
                margin: _indicatorMargin,
                revealFraction: _revealFraction,
                color: context.colors.inkSubtle,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GapIndicator extends StatelessWidget {
  const _GapIndicator({
    required this.extent,
    required this.isSpinning,
    required this.triggerDistance,
    required this.radius,
    required this.margin,
    required this.revealFraction,
    required this.color,
  });

  final double extent;
  final bool isSpinning;
  final double triggerDistance;
  final double radius;
  final double margin;
  final double revealFraction;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (extent <= 0) return const SizedBox.shrink();
    final progress = (extent / triggerDistance).clamp(0.0, 1.0);
    final opacity = isSpinning ? 1.0 : (progress / revealFraction).clamp(0.0, 1.0);
    final indicator = isSpinning
        ? CupertinoActivityIndicator(radius: radius, color: color)
        : CupertinoActivityIndicator.partiallyRevealed(radius: radius, color: color, progress: progress);
    return ClipRect(
      child: SizedBox(
        height: extent,
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: 0,
          maxHeight: double.infinity,
          child: Padding(
            padding: EdgeInsets.only(top: margin),
            child: Opacity(opacity: opacity, child: indicator),
          ),
        ),
      ),
    );
  }
}

class _HoldPhysics extends ScrollPhysics {
  const _HoldPhysics({required this.hold, super.parent});

  final ValueListenable<double> hold;

  @override
  _HoldPhysics applyTo(ScrollPhysics? ancestor) => _HoldPhysics(hold: hold, parent: buildParent(ancestor));

  @override
  Simulation? createBallisticSimulation(ScrollMetrics position, double velocity) {
    final extent = hold.value;
    if (extent > 0 && position.axis == Axis.vertical && position.pixels < position.minScrollExtent) {
      final target = position.minScrollExtent - extent;
      final tolerance = toleranceFor(position);
      if ((position.pixels - target).abs() < tolerance.distance && velocity.abs() < tolerance.velocity) return null;
      return ScrollSpringSimulation(spring, position.pixels, target, velocity, tolerance: tolerance);
    }
    return super.createBallisticSimulation(position, velocity);
  }
}

void _runOutsideFrame(VoidCallback action) {
  if (SchedulerBinding.instance.schedulerPhase != SchedulerPhase.persistentCallbacks) {
    action();
    return;
  }
  SchedulerBinding.instance.addPostFrameCallback((_) => action());
}
