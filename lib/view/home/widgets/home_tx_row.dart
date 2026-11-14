import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_transaction_row.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/view/home/widgets/home_format.dart';

class HomeTxRow extends StatelessWidget {
  const HomeTxRow({super.key, required this.transaction, this.onTap, this.showsDivider = true});

  final TransactionRecord transaction;
  final VoidCallback? onTap;
  final bool showsDivider;

  bool get _usesInitials => transaction.type == TransactionType.transfer || transaction.type == TransactionType.payment;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = transaction;
    final amountColor = t.isFailed ? c.inkSubtle : (t.isPending ? c.warning : (t.isCredit ? c.success : c.danger));
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ZlSize.row),
      child: Row(
        children: [
          _usesInitials
              ? ZlAvatar(initials: ZlFormat.initials(t.counterparty))
              : ZlAvatar(icon: ZlTransactionRow.iconOf(t.type)),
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
                          Text(HomeFormat.titleOf(t), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium),
                          const SizedBox(height: ZlSpace.s1),
                          Text(HomeFormat.date(t.createdAt), style: context.type.body.copyWith(color: c.inkMuted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: ZlSpace.s3),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          HomeFormat.signed(t.amount, isCredit: t.isCredit),
                          textAlign: TextAlign.right,
                          style: context.type.bodyBold.copyWith(color: amountColor),
                        ),
                        if (t.isPending) ...[
                          const SizedBox(height: ZlSpace.s1),
                          Text(t.status.label, style: context.type.body.copyWith(color: c.warning)),
                        ] else if (t.isFailed) ...[
                          const SizedBox(height: ZlSpace.s1),
                          const ZlBadge.failed(),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      excludeSemantics: onTap != null,
      label: '${HomeFormat.titleOf(t)}, ${HomeFormat.signed(t.amount, isCredit: t.isCredit)}, ${HomeFormat.date(t.createdAt)}',
      child: onTap == null ? row : ZlPressable.row(onTap: onTap, child: row),
    );
  }
}
