import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';

class OnboardingParallax extends StatelessWidget {
  const OnboardingParallax({
    super.key,
    required this.pages,
    required this.index,
    required this.shift,
    required this.fadeRate,
    required this.child,
  });

  static const double artShift = 40;
  static const double dotsShift = -10;
  static const double titleShift = -20;
  static const double bodyShift = -30;
  static const double artFade = 1.2;
  static const double dotsFade = 1.5;
  static const double titleFade = 1.6;
  static const double bodyFade = 2;

  final PageController pages;
  final int index;
  final double shift;
  final double fadeRate;
  final Widget child;

  double _offset() {
    if (!pages.hasClients || !pages.position.haveDimensions) return 0;
    return ((pages.page ?? index.toDouble()) - index).clamp(-1.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    if (context.reducesMotion) return child;
    return AnimatedBuilder(
      animation: pages,
      child: child,
      builder: (context, child) {
        final offset = _offset();
        return Opacity(
          opacity: 1 - (offset.abs() * fadeRate).clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(offset * shift, 0), child: child),
        );
      },
    );
  }
}
