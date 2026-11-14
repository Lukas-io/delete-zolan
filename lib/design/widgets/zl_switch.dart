import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

class ZlSwitch extends StatefulWidget {
  const ZlSwitch({super.key, required this.label, required this.isOn, required this.onChanged});

  static const double knob = 16;
  static const double padding = 2;
  static const double pressedStretch = 3;
  static const double disabledOpacity = 0.5;

  final String label;
  final bool isOn;
  final ValueChanged<bool>? onChanged;

  @override
  State<ZlSwitch> createState() => _ZlSwitchState();
}

class _ZlSwitchState extends State<ZlSwitch> {
  bool _isPressed = false;

  void _toggle() {
    ZlHaptics.toggled();
    widget.onChanged!(!widget.isOn);
  }

  void _setPressed(bool value) {
    if (_isPressed != value && widget.onChanged != null) setState(() => _isPressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final stretch = _isPressed && !context.reducesMotion ? ZlSwitch.pressedStretch : 0.0;
    return Semantics(
      label: widget.label,
      toggled: widget.isOn,
      enabled: widget.onChanged != null,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _setPressed(true),
        onTapUp: (_) => _setPressed(false),
        onTapCancel: () => _setPressed(false),
        onTap: widget.onChanged == null ? null : _toggle,
        child: AnimatedOpacity(
          duration: ZlMotion.of(context, ZlMotion.quick),
          curve: ZlMotion.fadeCurve,
          opacity: widget.onChanged == null ? ZlSwitch.disabledOpacity : 1,
          child: AnimatedContainer(
            duration: ZlMotion.of(context, ZlMotion.quick),
            width: ZlSize.toggleWidth,
            height: ZlSize.toggleHeight,
            padding: const EdgeInsets.all(ZlSwitch.padding),
            decoration: BoxDecoration(
              color: widget.isOn ? c.brandPressed : c.control,
              borderRadius: BorderRadius.circular(ZlRadius.full),
            ),
            child: AnimatedAlign(
              duration: ZlMotion.of(context, ZlMotion.elastic),
              curve: ZlMotion.springSnappy,
              alignment: widget.isOn ? Alignment.centerRight : Alignment.centerLeft,
              child: AnimatedContainer(
                duration: ZlMotion.of(context, ZlMotion.quick),
                curve: ZlMotion.springSmooth,
                width: ZlSwitch.knob + stretch,
                height: ZlSwitch.knob,
                decoration: BoxDecoration(
                  color: c.onBrand,
                  borderRadius: BorderRadius.circular(ZlRadius.full),
                  boxShadow: context.shadows.small,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
