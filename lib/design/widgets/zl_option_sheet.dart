import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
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
}) {
  return showZlSheet<T>(
    context,
    title: title,
    builder: (sheetContext) => _OptionSheetBody<T>(
      options: options,
      labelOf: labelOf,
      selected: selected,
      searchPlaceholder: searchPlaceholder,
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
    required this.onPick,
  });

  final List<T> options;
  final String Function(T option) labelOf;
  final T? selected;
  final String? searchPlaceholder;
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

  @override
  Widget build(BuildContext context) {
    final matches = _matches;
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
          ZlRadioRow(
            label: widget.labelOf(matches[i]),
            isSelected: matches[i] == widget.selected,
            showsDivider: i < matches.length - 1,
            onTap: () => widget.onPick(matches[i]),
          ),
      ],
    );
  }
}
