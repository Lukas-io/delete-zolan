import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlModalBackdrop extends StatelessWidget {
  const ZlModalBackdrop({super.key, required this.animation});

  static const double blur = 4;

  static const ImageFilterConfig _filter = ImageFilterConfig.blur(sigmaX: blur, sigmaY: blur, bounded: true);

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final eased = CurvedAnimation(
      parent: animation,
      curve: ZlMotion.springSmooth,
      reverseCurve: ZlMotion.springSmooth.flipped,
    );
    return IgnorePointer(
      child: RepaintBoundary(
        child: FadeTransition(
          opacity: eased,
          child: BackdropFilter(
            filterConfig: _filter,
            child: ColoredBox(color: context.colors.scrim, child: const SizedBox.expand()),
          ),
        ),
      ),
    );
  }
}

class ZlSheetRoute<T> extends ModalBottomSheetRoute<T> {
  ZlSheetRoute({
    required super.builder,
    required super.isScrollControlled,
    super.capturedThemes,
    super.barrierLabel,
    super.barrierOnTapHint,
    super.backgroundColor,
    super.isDismissible,
    super.enableDrag,
    super.sheetAnimationStyle,
  }) : super(modalBarrierColor: Colors.transparent);

  @override
  Widget buildModalBarrier() {
    return Stack(
      fit: StackFit.expand,
      children: [
        ZlModalBackdrop(animation: animation!),
        super.buildModalBarrier(),
      ],
    );
  }
}
