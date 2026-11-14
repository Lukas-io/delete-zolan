import 'package:flutter/material.dart';
import 'package:zolan/core/copy/auth_copy.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_page_dots.dart';
import 'package:zolan/view/auth/widgets/onboarding_parallax.dart';
import 'package:zolan/view/auth/widgets/onboarding_slide.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.slide,
    required this.index,
    required this.pages,
    required this.entersOnOpen,
  });

  final OnboardingSlide slide;
  final int index;
  final PageController pages;
  final bool entersOnOpen;

  static const double _artOverflow = ZlSpace.s6;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(ZlSpace.gutter),
            child: OnboardingParallax(
              pages: pages,
              index: index,
              shift: OnboardingParallax.artShift,
              fadeRate: OnboardingParallax.artFade,
              child: LayoutBuilder(
                builder: (context, box) => OverflowBox(
                  maxWidth: slide.artSize.width,
                  maxHeight: box.maxHeight + _artOverflow,
                  alignment: Alignment.bottomCenter,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.bottomCenter,
                    child: ExcludeSemantics(child: slide.art),
                  ).zlEnter(context, isActive: entersOnOpen),
                ),
              ),
            ),
          ),
        ),
        OnboardingParallax(
          pages: pages,
          index: index,
          shift: OnboardingParallax.dotsShift,
          fadeRate: OnboardingParallax.dotsFade,
          child: Semantics(
            label: AuthOnboardingCopy.slideOf(index + 1, OnboardingSlides.count),
            excludeSemantics: true,
            child: ZlPageDots(count: OnboardingSlides.count, index: index),
          ).zlEnter(context, index: 1, isActive: entersOnOpen),
        ),
        const SizedBox(height: ZlSpace.s3),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          child: Column(
            children: [
              OnboardingParallax(
                pages: pages,
                index: index,
                shift: OnboardingParallax.titleShift,
                fadeRate: OnboardingParallax.titleFade,
                child: Semantics(
                  header: true,
                  child: Text(slide.title, textAlign: TextAlign.center, style: context.type.h3),
                ).zlEnter(context, index: 2, isActive: entersOnOpen),
              ),
              const SizedBox(height: ZlSpace.s1),
              OnboardingParallax(
                pages: pages,
                index: index,
                shift: OnboardingParallax.bodyShift,
                fadeRate: OnboardingParallax.bodyFade,
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: slide.bodyWidth),
                  child: Text(slide.body, textAlign: TextAlign.center, style: context.type.body.copyWith(color: c.inkMuted)),
                ).zlEnter(context, index: 3, isActive: entersOnOpen),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
