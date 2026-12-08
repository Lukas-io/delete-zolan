import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_step_transition.dart';
import 'package:zolan/design/motion/zl_motion.dart';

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
