import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sprung/sprung.dart';
import 'package:zolan/design/motion/zl_step_transition.dart';
import 'package:zolan/design/theme/zl_context.dart';

abstract final class ZlMotion {
  static const press = Duration(milliseconds: 100);
  static const pressRelease = Duration(milliseconds: 150);
  static const longPress = Duration(milliseconds: 250);
  static const reactHold = Duration(milliseconds: 200);
  static const reactFlightHold = Duration(milliseconds: 120);
  static const quick = Duration(milliseconds: 150);
  static const choiceHold = Duration(milliseconds: 180);
  static const standard = Duration(milliseconds: 220);
  static const goFade = Duration(milliseconds: 180);
  static const handoff = Duration(milliseconds: 300);
  static const loaderGrace = Duration(milliseconds: 150);
  static const refreshMinimum = Duration(milliseconds: 800);
  static const morph = Duration(milliseconds: 360);
  static const enter = Duration(milliseconds: 420);
  static const stepChange = Duration(milliseconds: 520);
  static const pageTurn = Duration(milliseconds: 1000);
  static final Curve pageTurnCurve = Sprung(32);
  static const enterStep = Duration(milliseconds: 40);
  static const enterWindow = Duration(milliseconds: 700);
  static const int enterMaxSteps = 6;
  static const appear = Duration(milliseconds: 220);
  static const sectionEnter = Duration(milliseconds: 240);
  static const sectionStep = Duration(milliseconds: 30);
  static const int sectionMaxSteps = 3;
  static const double sectionRise = 8;

  static final springSmooth = ZlSpringCurve(bounce: 0);
  static final springSnappy = ZlSpringCurve(bounce: 0.15);
  static final springBouncy = ZlSpringCurve(bounce: 0.3);
  static final springSoft = ZlSpringCurve(bounce: 0.35);
  static const pulse = Duration(milliseconds: 700);
  static const bump = Duration(milliseconds: 420);
  static const elastic = Duration(milliseconds: 520);
  static const sheetIn = Duration(milliseconds: 360);
  static const sheetOut = Duration(milliseconds: 240);

  static const imageReveal = Duration(milliseconds: 360);
  static const imageRevealCurve = Curves.easeOutCubic;
  static const imageSpinnerGrace = Duration(milliseconds: 300);
  static const imageSpinnerFade = Duration(milliseconds: 200);

  static const fadeCurve = Curves.easeOut;
  static const glideCurve = Curves.easeOutCubic;
  static const fadeExitCurve = Curves.easeIn;

  static Duration of(BuildContext context, Duration duration) => context.reducesMotion ? Duration.zero : duration;

  static AnimationStyle sheet(BuildContext context) => context.reducesMotion
      ? AnimationStyle.noAnimation
      : AnimationStyle(
          duration: sheetIn,
          reverseDuration: sheetOut,
          curve: springSmooth,
          reverseCurve: springSmooth.flipped,
        );
}

class ZlSpringCurve extends Curve {
  ZlSpringCurve({required this.bounce})
    : _simulation = SpringSimulation(SpringDescription.withDurationAndBounce(bounce: bounce), 0, 1, 0) {
    _settle = _settleTime(_simulation);
  }

  static const double _tolerance = 0.005;
  static const double _step = 0.001;

  final double bounce;
  final SpringSimulation _simulation;
  late final double _settle;

  SpringDescription get description => SpringDescription.withDurationAndBounce(bounce: bounce);

  static double _settleTime(SpringSimulation simulation) {
    var last = 0.0;
    for (var t = 0.0; t < 5; t += _step) {
      if ((simulation.x(t) - 1).abs() > _tolerance) last = t;
    }
    return last + _step;
  }

  @override
  double transformInternal(double t) => _simulation.x(t * _settle);
}

extension ZlEnter on Widget {
  Widget zlEnter(BuildContext context, {int index = 0, bool isActive = true}) {
    if (context.reducesMotion) return this;
    final delay = ZlMotion.sectionStep * index.clamp(0, ZlMotion.sectionMaxSteps);
    return animate(value: isActive ? 0 : 1, target: 1)
        .fadeIn(duration: ZlMotion.sectionEnter, delay: delay, curve: ZlMotion.fadeCurve)
        .moveY(begin: ZlMotion.sectionRise, end: 0, duration: ZlMotion.sectionEnter, delay: delay, curve: ZlMotion.glideCurve);
  }
}

class ZlHandoff extends StatefulWidget {
  const ZlHandoff({
    super.key,
    required this.value,
    required this.child,
    this.alignment = Alignment.topCenter,
    this.sizesToActive = false,
    this.scales = false,
    this.onSettled,
  });

  final Object value;
  final Widget child;
  final AlignmentGeometry alignment;
  final bool sizesToActive;
  final bool scales;
  final VoidCallback? onSettled;

  @override
  State<ZlHandoff> createState() => _ZlHandoffState();
}

class _ZlHandoffState extends State<ZlHandoff> with TickerProviderStateMixin {
  late final List<_HandoffSlot> _slots = [
    _HandoffSlot(this, _onCleared, _onShown),
    _HandoffSlot(this, _onCleared, _onShown),
  ];
  int _active = 0;
  bool _isFirstShow = true;

  @override
  void initState() {
    super.initState();
    _slots[_active].show(widget.child, duration: Duration.zero, curve: _curve);
    _isFirstShow = false;
  }

  Curve get _curve => widget.scales ? Curves.linear : Curves.easeInOut;

  Duration _duration(BuildContext context) =>
      widget.scales ? ZlStepTransition.duration(context) : ZlMotion.of(context, ZlMotion.handoff);

  @override
  void didUpdateWidget(ZlHandoff oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) {
      _slots[_active].content = widget.child;
      return;
    }
    final duration = _duration(context);
    _slots[_active].hide(duration, curve: _curve);
    _active = 1 - _active;
    _slots[_active].show(widget.child, duration: duration, curve: _curve);
  }

  void _onCleared() {
    if (mounted) setState(() {});
  }

  void _onShown() {
    if (!_isFirstShow && mounted) widget.onSettled?.call();
  }

  @override
  void dispose() {
    for (final slot in _slots) {
      slot.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: widget.alignment,
      fit: StackFit.passthrough,
      children: [for (var i = 0; i < _slots.length; i++) _slot(i)],
    );
  }

  Widget _slot(int index) {
    final isActive = index == _active;
    final slot = _slots[index].build(isActive: isActive, scales: widget.scales);
    if (isActive || !widget.sizesToActive) return slot;
    final isBottom = widget.alignment.resolve(TextDirection.ltr).y > 0;
    return Positioned(left: 0, right: 0, top: isBottom ? null : 0, bottom: isBottom ? 0 : null, child: slot);
  }
}

class _HandoffSlot {
  _HandoffSlot(TickerProvider vsync, VoidCallback onCleared, VoidCallback onShown)
    : fade = AnimationController(vsync: vsync) {
    fade.addStatusListener((status) {
      if (status == AnimationStatus.completed && _isActive) onShown();
      if (status != AnimationStatus.dismissed || content == null || _isActive) return;
      content = null;
      onCleared();
    });
  }

  final AnimationController fade;
  Widget? content;
  bool _isActive = false;

  void show(Widget child, {required Duration duration, required Curve curve}) {
    _isActive = true;
    content = child;
    if (duration == Duration.zero) {
      fade.value = 1;
      return;
    }
    fade.animateTo(1, duration: duration * (1 - fade.value), curve: curve);
  }

  void hide(Duration duration, {required Curve curve}) {
    _isActive = false;
    if (duration == Duration.zero) {
      fade.value = 0;
      return;
    }
    fade.animateBack(0, duration: duration * fade.value, curve: curve);
  }

  Widget build({required bool isActive, required bool scales}) {
    final child = content;
    if (child == null) return const SizedBox.shrink();
    return IgnorePointer(
      ignoring: !isActive,
      child: ExcludeSemantics(
        excluding: !isActive,
        child: HeroMode(
          enabled: isActive,
          child: scales
              ? ZlStepLayer(progress: fade, isEntering: isActive, child: child)
              : FadeTransition(opacity: fade, child: child),
        ),
      ),
    );
  }

  void dispose() => fade.dispose();
}

class ZlReveal extends StatelessWidget {
  const ZlReveal({
    super.key,
    required this.isVisible,
    required this.child,
    this.duration = ZlMotion.morph,
    this.reverseDuration = ZlMotion.standard,
    this.exitCurve = ZlMotion.fadeExitCurve,
  });

  final bool isVisible;
  final Widget child;
  final Duration duration;
  final Duration reverseDuration;
  final Curve exitCurve;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: ZlMotion.of(context, duration),
      reverseDuration: ZlMotion.of(context, reverseDuration),
      switchInCurve: ZlMotion.springSmooth,
      switchOutCurve: exitCurve,
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: _ZlRevealSize(animation: animation, child: child),
      ),
      layoutBuilder: (current, previous) =>
          Stack(alignment: Alignment.topCenter, clipBehavior: Clip.none, children: [...previous, ?current]),
      child: isVisible ? child : const SizedBox(width: double.infinity),
    );
  }
}

class _ZlRevealSize extends StatelessWidget {
  const _ZlRevealSize({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) => ClipRect(
        clipBehavior: animation.isCompleted ? Clip.none : Clip.hardEdge,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: math.max(animation.value, 0.0),
          child: child,
        ),
      ),
    );
  }
}

class ZlMorph extends StatelessWidget {
  const ZlMorph({
    super.key,
    required this.child,
    this.alignment = Alignment.topCenter,
    this.clipBehavior = Clip.none,
    this.duration = ZlMotion.morph,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;
  final Clip clipBehavior;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: ZlMotion.of(context, duration),
      curve: ZlMotion.springSmooth,
      alignment: alignment,
      clipBehavior: clipBehavior,
      child: child,
    );
  }
}

class ZlGrowBar extends StatelessWidget {
  const ZlGrowBar({super.key, required this.share, required this.child});

  final double share;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: share.clamp(0.0, 1.0)),
      duration: ZlMotion.of(context, ZlMotion.morph),
      curve: ZlMotion.springSmooth,
      builder: (context, value, child) => FractionallySizedBox(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: value.clamp(0.0, 1.0),
        heightFactor: 1,
        child: child,
      ),
      child: child,
    );
  }
}
