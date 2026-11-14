import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

class ZlDimOverlay extends StatefulWidget {
  const ZlDimOverlay({super.key, required this.isVisible, required this.child, this.showsSpinner = true});

  final bool isVisible;
  final bool showsSpinner;
  final Widget child;

  @override
  State<ZlDimOverlay> createState() => _ZlDimOverlayState();
}

class _ZlDimOverlayState extends State<ZlDimOverlay> {
  late bool _isSpinnerMounted = widget.isVisible;

  @override
  void didUpdateWidget(ZlDimOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isVisible) _isSpinnerMounted = true;
  }

  void _onFadeEnd() {
    if (!widget.isVisible && _isSpinnerMounted) setState(() => _isSpinnerMounted = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasSpinner = widget.showsSpinner && _isSpinnerMounted;
    return Stack(
      children: [
        widget.child,
        Positioned.fill(
          child: IgnorePointer(
            ignoring: !widget.isVisible,
            child: AnimatedOpacity(
              opacity: widget.isVisible ? 1 : 0,
              duration: ZlMotion.of(context, ZlMotion.standard),
              curve: ZlMotion.fadeCurve,
              onEnd: _onFadeEnd,
              child: ColoredBox(
                color: c.scrim,
                child: hasSpinner ? Center(child: ZlSpinner(color: c.brand, size: 28)) : null,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
