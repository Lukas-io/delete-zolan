import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlCheckbox extends StatelessWidget {
  const ZlCheckbox({super.key, required this.isChecked, this.onChanged, this.size = 20});

  final bool isChecked;
  final ValueChanged<bool>? onChanged;
  final double size;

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
            shape: BoxShape.circle,
            border: Border.all(color: isChecked ? c.brand : c.lineStrong),
          ),
          alignment: Alignment.center,
          child: isChecked
              ? Container(
                  width: size * 0.4,
                  height: size * 0.4,
                  decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
                )
              : null,
        ),
      ),
    );
  }
}

class ZlCheckRow extends StatelessWidget {
  const ZlCheckRow({super.key, required this.label, required this.isMet});

  final String label;
  final bool isMet;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: ZlMotion.of(context, ZlMotion.quick),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: isMet ? c.brandSoft : c.surface1,
            shape: BoxShape.circle,
            border: Border.all(color: isMet ? c.brand : c.lineStrong),
          ),
          alignment: Alignment.center,
          child: isMet ? ZlIcon(ZlIcons.check, size: 12, color: c.brand) : null,
        ),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: context.type.smallMedium.copyWith(color: c.ink.withValues(alpha: 0.85)))),
      ],
    );
  }
}
