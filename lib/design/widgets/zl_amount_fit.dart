import 'dart:math' as math;

import 'package:flutter/material.dart';

class ZlAmountFit extends StatelessWidget {
  const ZlAmountFit({super.key, required this.text, required this.style, required this.builder, this.reserve = 4});

  static const double minScale = 0.5;

  final String text;
  final TextStyle style;
  final Widget Function(TextStyle fitted) builder;
  final double reserve;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final size = style.fontSize;
        if (size == null || !box.hasBoundedWidth) return builder(style);
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textDirection: Directionality.of(context),
          textScaler: scaler,
          maxLines: 1,
        )..layout();
        final room = math.max(0.0, box.maxWidth - reserve);
        final scale = painter.width <= room ? 1.0 : math.max(minScale, room / painter.width);
        painter.dispose();
        return builder(scale == 1 ? style : style.copyWith(fontSize: size * scale));
      },
    );
  }
}
