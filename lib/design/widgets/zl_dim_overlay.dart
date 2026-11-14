import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

class ZlDimOverlay extends StatelessWidget {
  const ZlDimOverlay({super.key, required this.isVisible, required this.child, this.showsSpinner = true});

  final bool isVisible;
  final bool showsSpinner;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !isVisible,
            child: AnimatedOpacity(
              opacity: isVisible ? 1 : 0,
              duration: ZlMotion.of(context, ZlMotion.standard),
              curve: ZlMotion.fadeCurve,
              child: ColoredBox(
                color: c.scrim,
                child: showsSpinner ? Center(child: ZlSpinner(color: c.brand, size: 28)) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
