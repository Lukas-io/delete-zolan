import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlCheckbox extends StatelessWidget {
  const ZlCheckbox({super.key, required this.isChecked, this.onChanged, this.size = 20, this.isSquare = false});

  final bool isChecked;
  final ValueChanged<bool>? onChanged;
  final double size;
  final bool isSquare;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      checked: isChecked,
      child: ZlPressable.text(
        onTap: onChanged == null ? null : () => onChanged!(!isChecked),
        child: AnimatedContainer(
          duration: ZlMotion.of(context, ZlMotion.quick),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: isChecked ? c.brandSoft : c.surface1,
            shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: isSquare ? BorderRadius.circular(ZlRadius.sm) : null,
            border: Border.all(color: isChecked ? c.brand : c.control),
          ),
          alignment: Alignment.center,
          child: AnimatedScale(
            scale: isChecked ? 1 : 0,
            duration: ZlMotion.of(context, ZlMotion.quick),
            curve: ZlMotion.springSnappy,
            child: isSquare
                ? ZlIcon(ZlIcons.check, size: size * 0.7, color: c.brand)
                : Container(
                    width: size * 0.4,
                    height: size * 0.4,
                    decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
                  ),
          ),
        ),
      ),
    );
  }
}

class ZlCheckRow extends StatelessWidget {
  const ZlCheckRow({super.key, required this.label, required this.isMet});

  final String label;
  final bool isMet;

  static const double _size = 16;
  static const double _checkSize = 12;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      checked: isMet,
      child: Row(
        children: [
          AnimatedContainer(
            duration: ZlMotion.of(context, ZlMotion.quick),
            curve: ZlMotion.fadeCurve,
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              color: isMet ? c.successSoft : c.surface1,
              shape: BoxShape.circle,
              border: Border.all(color: isMet ? c.success : c.control),
            ),
            alignment: Alignment.center,
            child: isMet ? ZlIcon(ZlIcons.check, size: _checkSize, color: c.success) : null,
          ),
          const SizedBox(width: ZlSpace.s2),
          Expanded(
            child: Text(label, style: context.type.small.copyWith(color: c.inkMuted)),
          ),
        ],
      ),
    );
  }
}
