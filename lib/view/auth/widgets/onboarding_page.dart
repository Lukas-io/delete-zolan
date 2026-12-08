import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_page_dots.dart';
import 'package:zolan/view/auth/widgets/onboarding_choreo.dart';
import 'package:zolan/view/auth/widgets/onboarding_slide.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({
    super.key,
    required this.slide,
    required this.count,
    required this.index,
    required this.pages,
    required this.entersOnOpen,
  });

  final OnboardingSlide slide;
  final int count;
  final int index;
  final PageController pages;
  final bool entersOnOpen;

  static const double _artShare = 0.55;
  static const double _artGap = 24;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(
      builder: (context, box) => Column(
        children: [
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, 0, ZlSpace.gutter, _artGap),
            child: OnboardingChoreo(
              pages: pages,
              index: index,
              beat: OnboardingBeat.art,
              child: SizedBox(
                width: ZlOnboardingMetrics.artBox.width,
                height: math.min(ZlOnboardingMetrics.artBox.height, box.maxHeight * _artShare),
                child: ExcludeSemantics(child: slide.art).zlEnter(context, isActive: entersOnOpen),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Column(
              children: [
                OnboardingChoreo(
                  pages: pages,
                  index: index,
                  beat: OnboardingBeat.dots,
                  child: ZlPageDots(count: count, index: index % count),
                ),
                const SizedBox(height: ZlSpace.s3),
                OnboardingChoreo(
                  pages: pages,
                  index: index,
                  beat: OnboardingBeat.title,
                  child: Semantics(
                    header: true,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: slide.titleWidth ?? double.infinity),
                      child: Text(slide.title, textAlign: TextAlign.center, style: context.type.h3),
                    ),
                  ).zlEnter(context, index: 2, isActive: entersOnOpen),
                ),
                const SizedBox(height: ZlSpace.s1),
                OnboardingChoreo(
                  pages: pages,
                  index: index,
                  beat: OnboardingBeat.body,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: slide.bodyWidth),
                    child: Text(
                      slide.body,
                      textAlign: TextAlign.center,
                      style: context.type.body.copyWith(color: c.inkMuted),
                    ),
                  ).zlEnter(context, index: 3, isActive: entersOnOpen),
                ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
