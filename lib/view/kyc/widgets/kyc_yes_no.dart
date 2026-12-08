import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class KycYesNo extends StatelessWidget {
  const KycYesNo({super.key, required this.label, required this.value, required this.onChanged});

  final String label;
  final String? value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: context.type.bodyMedium),
        const SizedBox(height: ZlSpace.s2),
        Row(
          children: [
            Expanded(
              child: _Choice(
                label: context.strings.kycYes,
                isSelected: value == context.strings.kycYes,
                onTap: () => onChanged(true),
              ),
            ),
            const SizedBox(width: ZlSpace.s3),
            Expanded(
              child: _Choice(
                label: context.strings.kycNo,
                isSelected: value == context.strings.kycNo,
                onTap: () => onChanged(false),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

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
        child: AnimatedContainer(
          duration: ZlMotion.of(context, ZlMotion.quick),
          height: ZlSize.field,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
          decoration: BoxDecoration(
            color: c.surface1,
            borderRadius: BorderRadius.circular(ZlRadius.md),
            border: Border.all(color: isSelected ? c.brand : c.line),
          ),
          child: Row(
            children: [
              Expanded(child: Text(label, style: context.type.bodyMedium)),
              IgnorePointer(child: ZlCheckbox(isChecked: isSelected)),
            ],
          ),
        ),
      ),
    );
  }
}
