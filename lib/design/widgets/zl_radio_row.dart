import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlRadioRow extends StatelessWidget {
  const ZlRadioRow({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.showsDivider = true,
    this.leading,
  });

  static const double _size = 20;
  static const double _dot = 8;

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final bool showsDivider;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: () {
          ZlHaptics.selectionChanged();
          onTap();
        },
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: ZlSpace.s3)],
                Expanded(child: Text(label, style: context.type.bodyMedium)),
                AnimatedContainer(
                  duration: ZlMotion.of(context, ZlMotion.quick),
                  width: _size,
                  height: _size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: isSelected ? c.brand : c.line),
                  ),
                  child: AnimatedScale(
                    scale: isSelected ? 1 : 0,
                    duration: ZlMotion.of(context, ZlMotion.quick),
                    curve: ZlMotion.springSnappy,
                    child: Container(
                      width: _dot,
                      height: _dot,
                      decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
