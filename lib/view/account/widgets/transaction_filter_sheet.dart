import 'package:flutter/material.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/transaction/transaction.dart';

class TransactionFilterResult {
  const TransactionFilterResult(this.type);

  final TransactionType? type;
}

Future<TransactionFilterResult?> showTransactionFilterSheet(
  BuildContext context, {
  required TransactionType? selected,
}) {
  return showZlSheet<TransactionFilterResult>(
    context,
    title: AccountCopy.filterTitle,
    builder: (sheetContext) {
      final options = <TransactionType?>[null, ...TransactionType.values];
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < options.length; i++)
            _FilterRow(
              label: options[i]?.label ?? AccountCopy.filterAll,
              isSelected: options[i] == selected,
              showsDivider: i < options.length - 1,
              onTap: () => Navigator.of(sheetContext).pop(TransactionFilterResult(options[i])),
            ),
        ],
      );
    },
  );
}

class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.label, required this.isSelected, required this.showsDivider, required this.onTap});

  final String label;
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
            Expanded(child: Text(label, style: context.type.bodyBold)),
            ZlCheckbox(isChecked: isSelected),
          ],
        ),
      ),
    );
  }
}
