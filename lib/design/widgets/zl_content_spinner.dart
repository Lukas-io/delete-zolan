import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

class ZlContentSpinner extends StatelessWidget {
  const ZlContentSpinner({super.key, this.size = 28});

  final double size;

  @override
  Widget build(BuildContext context) {
    final spinner = ZlSpinner(color: context.colors.inkSubtle, size: size);
    if (context.reducesMotion) return Center(child: spinner);
    return Center(
      child: spinner.animate().fadeIn(
        delay: ZlMotion.loaderGrace,
        duration: ZlMotion.imageSpinnerFade,
        curve: ZlMotion.fadeCurve,
      ),
    );
  }
}
