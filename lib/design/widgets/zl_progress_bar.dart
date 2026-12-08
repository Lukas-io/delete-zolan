import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/theme/zl_palette.dart';

class ZlProgressBar extends StatelessWidget {
  const ZlProgressBar({super.key, required this.value, this.bleed = ZlSpace.s2});

  final double value;
  final double bleed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth + 2 * bleed;
        return SizedBox(
          height: 6,
          child: OverflowBox(minWidth: width, maxWidth: width, child: _track(context, c)),
        );
      },
    );
  }

  Widget _track(BuildContext context, ZlPalette c) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(ZlRadius.full),
      child: Container(
        height: 6,
        color: c.fill,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0.0, 1.0)),
          duration: ZlMotion.of(context, ZlMotion.morph),
          curve: ZlMotion.springSmooth,
          builder: (context, v, _) => FractionallySizedBox(
            widthFactor: v,
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.brand, borderRadius: BorderRadius.circular(ZlRadius.full)),
              child: const SizedBox(height: 6),
            ),
          ),
        ),
      ),
    );
  }
}
