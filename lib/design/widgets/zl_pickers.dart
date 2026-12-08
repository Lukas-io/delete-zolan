import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_phone_field.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/common/currency.dart';

Future<Currency?> showZlCurrencySheet(
  BuildContext context, {
  required Currency selected,
  List<Currency>? options,
  String title = Copy.selectCurrency,
}) {
  final choices = options ?? CurrencyDirectory.all;
  return showZlSheet<Currency>(
    context,
    title: title,
    builder: (sheetContext) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < choices.length; i++)
          _PickerRow(
            title: '${choices[i].code} · ${choices[i].name}',
            leading: ZlFlag.currency(choices[i], size: ZlSize.flagRow),
            isSelected: choices[i] == selected,
            showsDivider: i < choices.length - 1,
            onTap: () => Navigator.of(sheetContext).pop(choices[i]),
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

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.title,
    required this.leading,
    required this.isSelected,
    required this.showsDivider,
    required this.onTap,
  });

  final String title;
  final Widget leading;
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
            leading,
            const SizedBox(width: ZlSpace.s3),
            Expanded(child: Text(title, style: context.type.bodyBold)),
            ZlCheckbox(isChecked: isSelected),
          ],
        ),
      ),
    );
  }
}
