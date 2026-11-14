import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/view/auth/widgets/onboarding_choreo.dart';

class OnboardingDots extends StatelessWidget {
  const OnboardingDots({super.key, required this.count, required this.index, required this.pages});

  static const double _frame = 8;
  static const double _restSize = 6;
  static const double _gap = 6;

  final int count;
  final int index;
  final PageController pages;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SizedBox(
      height: _frame,
      child: AnimatedBuilder(
        animation: pages,
        builder: (context, _) {
          final position = onboardingPagePosition(pages, index);
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < count; i++)
                Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : _gap),
                  child: _Dot(closeness: (1 - (position - i).abs()).clamp(0.0, 1.0), rest: c.control, active: c.brand),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.closeness, required this.rest, required this.active});

  final double closeness;
  final Color rest;
  final Color active;

  @override
  Widget build(BuildContext context) {
    final size = OnboardingDots._restSize + (OnboardingDots._frame - OnboardingDots._restSize) * closeness;
    return SizedBox.square(
      dimension: OnboardingDots._frame,
      child: Center(
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(color: Color.lerp(rest, active, closeness), shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}
