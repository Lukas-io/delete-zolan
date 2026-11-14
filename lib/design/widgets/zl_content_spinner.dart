import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
    final screenHeight = MediaQuery.sizeOf(context).height;
    if (context.reducesMotion) return _ScreenCentered(screenHeight: screenHeight, child: spinner);
    return _ScreenCentered(
      screenHeight: screenHeight,
      child: spinner.animate().fadeIn(
        delay: ZlMotion.loaderGrace,
        duration: ZlMotion.imageSpinnerFade,
        curve: ZlMotion.fadeCurve,
      ),
    );
  }
}

class _ScreenCentered extends SingleChildRenderObjectWidget {
  const _ScreenCentered({required this.screenHeight, required super.child});

  final double screenHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderScreenCentered(screenHeight);

  @override
  void updateRenderObject(BuildContext context, _RenderScreenCentered renderObject) {
    renderObject.screenHeight = screenHeight;
  }
}

class _RenderScreenCentered extends RenderShiftedBox {
  _RenderScreenCentered(this._screenHeight) : super(null);

  double _screenHeight;

  set screenHeight(double value) {
    if (value == _screenHeight) return;
    _screenHeight = value;
    markNeedsPaint();
  }

  @override
  void performLayout() {
    final box = child;
    box?.layout(constraints.loosen(), parentUsesSize: true);
    final natural = box?.size ?? Size.zero;
    size = constraints.constrain(
      Size(
        constraints.hasBoundedWidth ? constraints.maxWidth : natural.width,
        constraints.hasBoundedHeight ? constraints.maxHeight : natural.height,
      ),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final box = child;
    if (box == null) return;
    final top = localToGlobal(Offset.zero).dy;
    final room = math.max(0.0, size.height - box.size.height);
    final onScreenCentre = _screenHeight / 2 - top - box.size.height / 2;
    final dy = onScreenCentre >= 0 && onScreenCentre <= room ? onScreenCentre : room / 2;
    final dx = (size.width - box.size.width) / 2;
    context.paintChild(box, offset + Offset(dx, dy));
  }
}
