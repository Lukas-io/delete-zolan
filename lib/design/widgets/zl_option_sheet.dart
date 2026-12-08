import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_radio_row.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';

Future<T?> showZlOptionSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required String Function(T option) labelOf,
  T? selected,
  String? searchPlaceholder,
  Widget? Function(T option)? leadingOf,
  bool Function(T option)? isChecked,
  ValueChanged<T>? onToggle,
}) {
  return showZlSheet<T>(
    context,
    title: title,
    builder: (sheetContext) => _OptionSheetBody<T>(
      options: options,
      labelOf: labelOf,
      selected: selected,
      searchPlaceholder: searchPlaceholder,
      leadingOf: leadingOf,
      isChecked: isChecked,
      onToggle: onToggle,
      onPick: (option) => Navigator.of(sheetContext).pop(option),
    ),
  );
}

class _OptionSheetBody<T> extends StatefulWidget {
  const _OptionSheetBody({
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.searchPlaceholder,
    required this.leadingOf,
    required this.isChecked,
    required this.onToggle,
    required this.onPick,
  });

  final List<T> options;
  final String Function(T option) labelOf;
  final T? selected;
  final String? searchPlaceholder;
  final Widget? Function(T option)? leadingOf;
  final bool Function(T option)? isChecked;
  final ValueChanged<T>? onToggle;
  final ValueChanged<T> onPick;

  @override
  State<_OptionSheetBody<T>> createState() => _OptionSheetBodyState<T>();
}

class _OptionSheetBodyState<T> extends State<_OptionSheetBody<T>> {
  String _query = '';

  List<T> get _matches {
    final needle = _query.trim().toLowerCase();
    return [
      for (final option in widget.options)
        if (widget.labelOf(option).toLowerCase().contains(needle)) option,
    ];
  }

  void _toggle(T option) {
    widget.onToggle!(option);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final matches = _matches;
    final isMulti = widget.onToggle != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.searchPlaceholder != null) ...[
          ZlTextField(
            placeholder: widget.searchPlaceholder,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.search,
            autocorrect: false,
            enableSuggestions: false,
            showsClear: true,
            onChanged: (value) => setState(() => _query = value),
            leading: ZlIcon(ZlIcons.search, size: ZlSize.iconField, color: context.colors.inkPlaceholder),
          ),
          const SizedBox(height: ZlSpace.s2),
        ],
        for (var i = 0; i < matches.length; i++)
          if (isMulti)
            _CheckOptionRow(
              label: widget.labelOf(matches[i]),
              leading: widget.leadingOf?.call(matches[i]),
              isChecked: widget.isChecked!(matches[i]),
              showsDivider: i < matches.length - 1,
              onTap: () => _toggle(matches[i]),
            )
          else
            ZlRadioRow(
              label: widget.labelOf(matches[i]),
              leading: widget.leadingOf?.call(matches[i]),
              isSelected: matches[i] == widget.selected,
              showsDivider: i < matches.length - 1,
              onTap: () => widget.onPick(matches[i]),
            ),
      ],
    );
  }
}

class _CheckOptionRow extends StatelessWidget {
  const _CheckOptionRow({
    required this.label,
    required this.leading,
    required this.isChecked,
    required this.showsDivider,
    required this.onTap,
  });

  final String label;
  final Widget? leading;
  final bool isChecked;
  final bool showsDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ZlPressable.row(
      onTap: () {
        ZlHaptics.selectionChanged();
        onTap();
      },
      child: DecoratedBox(
        decoration: BoxDecoration(border: showsDivider ? Border(bottom: BorderSide(color: context.colors.line)) : null),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: ZlSpace.s3)],
              Expanded(child: Text(label, style: context.type.bodyMedium)),
              const SizedBox(width: ZlSpace.s3),
              IgnorePointer(
                child: ZlCheckbox(isChecked: isChecked, isSquare: true),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
