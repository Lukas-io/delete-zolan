import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/transaction/transaction.dart';

class ZlTransactionRow extends StatelessWidget {
  const ZlTransactionRow({super.key, required this.transaction, this.onTap, this.showsDivider = true});

  final TransactionRecord transaction;
  final VoidCallback? onTap;
  final bool showsDivider;

  static ZlIcons iconOf(TransactionType type) => switch (type) {
    TransactionType.deposit => ZlIcons.arrowDown,
    TransactionType.withdrawal => ZlIcons.arrowUp,
    TransactionType.transfer => ZlIcons.arrowUpRight,
    TransactionType.conversion => ZlIcons.convert,
    TransactionType.payment => ZlIcons.card,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = transaction;
    final amountColor = t.isFailed ? c.inkSubtle : (t.isCredit ? c.success : c.danger);
    final row = Row(
      children: [
        Container(
          width: ZlSize.leading,
          height: ZlSize.leading,
          decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: ZlIcon(iconOf(t.type), size: ZlSize.iconField, color: c.ink),
        ),
        const SizedBox(width: ZlSpace.s3),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium),
                        const SizedBox(height: ZlSpace.s1),
                        Text(
                          ZlFormat.date(t.createdAt),
                          style: context.type.body.copyWith(color: c.inkMuted),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: ZlSpace.s3),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ZlFormat.signedMoney(t.amount, credit: t.isCredit),
                        style: context.type.bodyBold.copyWith(color: amountColor),
                      ),
                      const SizedBox(height: ZlSpace.s1),
                      if (t.isPending)
                        Text(t.status.label, style: context.type.body.copyWith(color: c.warning))
                      else if (t.isFailed)
                        const ZlBadge.failed()
                      else
                        Text(t.type.label, style: context.type.body.copyWith(color: c.inkMuted)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    final body = ConstrainedBox(constraints: const BoxConstraints(minHeight: ZlSize.row), child: row);
    return Semantics(
      button: onTap != null,
      excludeSemantics: onTap != null,
      label: '${t.title}, ${ZlFormat.signedMoney(t.amount, credit: t.isCredit)}, ${ZlFormat.date(t.createdAt)}',
      child: onTap == null ? body : ZlPressable.row(onTap: onTap, child: body),
    );
  }
}
