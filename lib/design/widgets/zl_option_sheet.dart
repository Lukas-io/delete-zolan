import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

Future<T?> showZlOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required String Function(T option) labelOf,
  T? selected,
}) {
  return showZlSheet<T>(
    context,
    title: title,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < options.length; i++)
          _OptionRow(
            label: labelOf(options[i]),
            isSelected: options[i] == selected,
            showsDivider: i < options.length - 1,
            onTap: () {
              ZlHaptics.selectionChanged();
              Navigator.of(sheetContext).pop(options[i]);
            },
          ),
      ],
    ),
  );
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.label, required this.isSelected, required this.showsDivider, required this.onTap});

  final String label;
  final bool isSelected;
  final bool showsDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
          decoration: BoxDecoration(
            border: showsDivider ? Border(bottom: BorderSide(color: context.colors.line)) : null,
          ),
          child: Row(
            children: [
              Expanded(child: Text(label, style: context.type.bodyMedium)),
              ZlCheckbox(isChecked: isSelected),
            ],
          ),
        ),
      ),
    );
  }
}
