import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_transaction_row.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/view/home/widgets/home_entry_row.dart';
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
    final title = HomeFormat.titleOf(t);
    final signed = ZlFormat.signedMoney(t.amount, credit: t.isCredit);
    final date = ZlFormat.ordinalDate(t.createdAt);
    return HomeEntryRow(
      avatar: _usesInitials
          ? ZlAvatar(initials: ZlFormat.initials(t.counterparty))
          : ZlAvatar(icon: ZlTransactionRow.iconOf(t.type)),
      title: title,
      subtitle: date,
      semanticsLabel: '$title, $signed, $date',
      onTap: onTap,
      showsDivider: showsDivider,
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            signed,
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
    );
  }
}
