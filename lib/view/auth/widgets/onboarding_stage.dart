import 'package:flutter/material.dart';
import 'package:zolan/core/copy/auth_copy.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_step_transition.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/view/auth/widgets/onboarding_choreo.dart';
import 'package:zolan/view/auth/widgets/onboarding_dots.dart';
import 'package:zolan/view/auth/widgets/onboarding_slide.dart';

class OnboardingStage extends StatefulWidget {
  const OnboardingStage({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  State<OnboardingStage> createState() => _OnboardingStageState();
}

class _OnboardingStageState extends State<OnboardingStage> with TickerProviderStateMixin {
  static const double _artOverflow = ZlSpace.s6;
  static const double _swipeTravel = 48;
  static const double _swipeFling = 400;

  late final List<AnimationController> _steps = [
    for (var i = 0; i < OnboardingSlides.count; i++) AnimationController(vsync: this, value: i == widget.index ? 1 : 0),
  ];
  double _travel = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final duration = ZlStepTransition.duration(context);
    for (final step in _steps) {
      step.duration = duration;
    }
  }

  @override
  void didUpdateWidget(OnboardingStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _steps[oldWidget.index].reverse();
    _steps[widget.index].forward();
  }

  @override
  void dispose() {
    for (final step in _steps) {
      step.dispose();
    }
    super.dispose();
  }

  void _endSwipe(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final direction = _travel.abs() >= _swipeTravel ? _travel : (velocity.abs() >= _swipeFling ? velocity : 0);
    _travel = 0;
    if (direction == 0) return;
    widget.onSelect(widget.index + (direction < 0 ? 1 : -1));
  }

  Widget _layers(
    Widget Function(Widget child, int index) layer,
    Widget Function(OnboardingSlide slide) build, {
    bool fill = false,
  }) {
    return Stack(
      alignment: Alignment.topCenter,
      fit: fill ? StackFit.expand : StackFit.loose,
      children: [
        for (var i = 0; i < OnboardingSlides.count; i++)
          layer(ExcludeSemantics(excluding: i != widget.index, child: build(OnboardingSlides.all[i])), i),
      ],
    );
  }

  Widget _artLayers() {
    return _layers(
      (child, i) => ZlStepLayer(key: ValueKey(i), progress: _steps[i], isEntering: i == widget.index, child: child),
      _art,
      fill: true,
    );
  }

  Widget _textLayers(OnboardingBeat beat, Widget Function(OnboardingSlide slide) build) {
    return _layers(
      (child, i) => OnboardingBeatLayer(
        key: ValueKey(i),
        beat: beat,
        progress: _steps[i],
        isEntering: i == widget.index,
        child: child,
      ),
      build,
    );
  }

  Widget _art(OnboardingSlide slide) {
    return LayoutBuilder(
      builder: (context, box) => OverflowBox(
        minWidth: 0,
        minHeight: 0,
        maxWidth: slide.artSize.width,
        maxHeight: box.maxHeight + _artOverflow,
        alignment: Alignment.bottomCenter,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.bottomCenter,
          child: ExcludeSemantics(child: slide.art),
        ),
      ),
    );
  }

  Widget _title(OnboardingSlide slide) {
    return Semantics(
      header: true,
      child: Text(slide.title, textAlign: TextAlign.center, style: context.type.h3),
    );
  }

  Widget _body(OnboardingSlide slide) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: slide.bodyWidth),
      child: Text(
        slide.body,
        textAlign: TextAlign.center,
        style: context.type.body.copyWith(color: context.colors.inkMuted),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) => _travel = 0,
      onHorizontalDragUpdate: (details) => _travel += details.delta.dx,
      onHorizontalDragEnd: _endSwipe,
      child: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                ZlSpace.gutter,
                ZlSpace.gutter,
                ZlSpace.gutter,
                ZlSpace.gutter - OnboardingDots.slop,
              ),
              child: _artLayers().zlEnter(context),
            ),
          ),
          Semantics(
            label: AuthOnboardingCopy.slideOf(widget.index + 1, OnboardingSlides.count),
            excludeSemantics: true,
            child: OnboardingDots(steps: _steps, onSelect: widget.onSelect),
          ).zlEnter(context, index: 1),
          const SizedBox(height: ZlSpace.s3 - OnboardingDots.slop),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Column(
              children: [
                _textLayers(OnboardingBeat.title, _title).zlEnter(context, index: 2),
                const SizedBox(height: ZlSpace.s1),
                _textLayers(OnboardingBeat.body, _body).zlEnter(context, index: 3),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
