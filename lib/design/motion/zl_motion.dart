import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:sprung/sprung.dart';
import 'package:zolan/design/motion/zl_spring_curve.dart';
import 'package:zolan/design/theme/zl_context.dart';

abstract final class ZlMotion {
  static const press = Duration(milliseconds: 100);
  static const quick = Duration(milliseconds: 150);
  static const standard = Duration(milliseconds: 220);
  static const goFade = Duration(milliseconds: 180);
  static const handoff = Duration(milliseconds: 300);
  static const loaderGrace = Duration(milliseconds: 150);
  static const copyConfirmation = Duration(milliseconds: 1800);
  static const refreshMinimum = Duration(milliseconds: 800);
  static const morph = Duration(milliseconds: 360);
  static const enter = Duration(milliseconds: 420);
  static const stepChange = Duration(milliseconds: 520);
  static const pageTurn = Duration(milliseconds: 1000);
  static final Curve pageTurnCurve = Sprung(32);
  static const appear = Duration(milliseconds: 220);
  static const sectionEnter = Duration(milliseconds: 240);
  static const sectionStep = Duration(milliseconds: 30);
  static const int sectionMaxSteps = 3;
  static const double sectionRise = 8;

  static final springSmooth = ZlSpringCurve(bounce: 0);
  static final springSnappy = ZlSpringCurve(bounce: 0.15);
  static final springBouncy = ZlSpringCurve(bounce: 0.3);
  static const elastic = Duration(milliseconds: 520);
  static const sheetIn = Duration(milliseconds: 360);
  static const sheetOut = Duration(milliseconds: 240);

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

extension ZlEnter on Widget {
  Widget zlEnter(BuildContext context, {int index = 0, bool isActive = true}) {
    if (context.reducesMotion) return this;
    final delay = ZlMotion.sectionStep * index.clamp(0, ZlMotion.sectionMaxSteps);
    return animate(value: isActive ? 0 : 1, target: 1)
        .fadeIn(duration: ZlMotion.sectionEnter, delay: delay, curve: ZlMotion.fadeCurve)
        .moveY(
          begin: ZlMotion.sectionRise,
          end: 0,
          duration: ZlMotion.sectionEnter,
          delay: delay,
          curve: ZlMotion.glideCurve,
        );
  }
}
