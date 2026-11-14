import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class OnboardingDots extends StatelessWidget {
  const OnboardingDots({super.key, required this.steps, required this.onSelect});

  static const double slop = 8;
  static const double _frame = 8;
  static const double _restSize = 6;
  static const double _gap = 6;

  final List<Animation<double>> steps;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < steps.length; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(i),
            child: SizedBox(
              width: _frame + _gap,
              height: _frame + 2 * slop,
              child: Center(
                child: _Dot(step: steps[i], rest: c.control, active: c.brand),
              ),
            ),
          ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.step, required this.rest, required this.active});

  final Animation<double> step;
  final Color rest;
  final Color active;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: step,
      builder: (context, _) {
        final closeness = ZlMotion.springSmooth.transform(step.value).clamp(0.0, 1.0);
        final size = OnboardingDots._restSize + (OnboardingDots._frame - OnboardingDots._restSize) * closeness;
        return SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(color: Color.lerp(rest, active, closeness), shape: BoxShape.circle),
          ),
        );
      },
    );
  }
}
