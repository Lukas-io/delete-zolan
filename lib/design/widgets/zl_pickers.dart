import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_phone_field.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/model/common/currency.dart';

Future<Currency?> showZlCurrencySheet(
  BuildContext context, {
  required Currency selected,
  List<Currency> options = Currency.values,
  String title = Copy.selectCurrency,
}) {
  return showZlSheet<Currency>(
    context,
    title: title,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < options.length; i++)
          _PickerRow(
            title: '${options[i].code} · ${options[i].name}',
            leading: ZlFlag.currency(options[i], size: ZlSize.flagRow),
            isSelected: options[i] == selected,
            showsDivider: i < options.length - 1,
            onTap: () => Navigator.of(sheetContext).pop(options[i]),
          ),
      ],
    ),
  );
}

Future<ZlDialCode?> showZlDialCodeSheet(
  BuildContext context, {
  required ZlDialCode selected,
  List<ZlDialCode> options = ZlDialCode.all,
  String title = Copy.selectCountry,
}) {
  return showZlSheet<ZlDialCode>(
    context,
    title: title,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < options.length; i++)
          _PickerRow(
            title: '${options[i].country} (${options[i].dial})',
            leading: ZlFlag(asset: options[i].flagAsset, size: ZlSize.flagRow),
            isSelected: options[i] == selected,
            showsDivider: i < options.length - 1,
            onTap: () => Navigator.of(sheetContext).pop(options[i]),
          ),
      ],
    ),
  );
}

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
          _PickerRow(
            title: widget.labelOf(matches[i]),
            isSelected: matches[i] == widget.selected,
            showsDivider: i < matches.length - 1,
            onTap: () => widget.onPick(matches[i]),
          ),
      ],
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.title,
    this.leading,
    required this.isSelected,
    required this.showsDivider,
    required this.onTap,
  });

  final String title;
  final Widget? leading;
  final bool isSelected;
  final bool showsDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlPressable.row(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
        decoration: BoxDecoration(
          border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null,
        ),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: ZlSpace.s3)],
            Expanded(child: Text(title, style: leading == null ? context.type.bodyMedium : context.type.bodyBold)),
            const SizedBox(width: ZlSpace.s3),
            ZlCheckbox(isChecked: isSelected),
          ],
        ),
      ),
    );
  }
}
