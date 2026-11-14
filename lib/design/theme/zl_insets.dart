import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:zolan/core/services/keyboard/zl_keyboard.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

abstract final class ZlInsets {
  static Widget keyboardAware(Widget child) => Builder(
    builder: (context) {
      final data = MediaQuery.of(context);
      final keyboard = data.viewInsets.bottom;
      return MediaQuery(
        data: keyboard <= 0
            ? data
            : data.copyWith(
                padding: data.padding.copyWith(bottom: math.max(0, data.padding.bottom - keyboard)),
                viewPadding: data.viewPadding.copyWith(bottom: math.max(0, data.viewPadding.bottom - keyboard)),
              ),
        child: child,
      );
    },
  );

  static bool hasKeyboard(BuildContext context) => MediaQuery.viewInsetsOf(context).bottom > 0;

  static double actionBottom(BuildContext context, {double gap = ZlSpace.s4}) {
    final progress = ZlKeyboard.progressOf(context);
    if (progress <= 0) return MediaQuery.viewPaddingOf(context).bottom + gap;
    final resting = MediaQueryData.fromView(View.of(context)).viewPadding.bottom + gap;
    return resting + (gap - resting) * progress;
  }

  static double sheetBottom(BuildContext context, double minimum) {
    final progress = ZlKeyboard.progressOf(context);
    final home = progress <= 0
        ? MediaQuery.viewPaddingOf(context).bottom
        : MediaQueryData.fromView(View.of(context)).viewPadding.bottom;
    final resting = math.max(minimum, home);
    return resting + (minimum - resting) * progress;
  }

  static double sheetMaxHeight(BuildContext context) {
    final media = MediaQuery.of(context);
    final top = MediaQueryData.fromView(View.of(context)).viewPadding.top;
    final room = media.size.height - media.viewInsets.bottom - top - ZlSpace.s2;
    return hasKeyboard(context) ? room : room.clamp(0, media.size.height * 0.92);
  }
}
