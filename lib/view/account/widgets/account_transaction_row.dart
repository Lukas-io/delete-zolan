import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/view/account/widgets/account_format.dart';

class AccountTransactionRow extends StatelessWidget {
  const AccountTransactionRow({super.key, required this.transaction, required this.onTap});

  final TransactionRecord transaction;
  final VoidCallback onTap;

  bool get _isConversion => transaction.type == TransactionType.conversion;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = transaction;
    final title = _isConversion ? t.title : t.counterparty;
    final amountColor = t.isFailed ? c.inkSubtle : (t.isCredit ? c.success : c.ink);
    final amount = ZlFormat.signedMoney(t.amount, credit: t.isCredit);
    final date = AccountFormat.ordinalDate(t.createdAt);
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: '$title, $amount, $date',
      child: ZlPressable.row(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ZlSize.row),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Row(
              children: [
                _isConversion
                    ? const ZlAvatar(icon: ZlIcons.payment)
                    : ZlAvatar(initials: ZlFormat.initials(t.counterparty)),
                const SizedBox(width: ZlSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium),
                      Text(date, style: context.type.body.copyWith(color: c.inkMuted)),
                    ],
                  ),
                ),
                const SizedBox(width: ZlSpace.s3),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(amount, style: context.type.bodyBold.copyWith(color: amountColor)),
                    if (t.isPending)
                      Text(t.status.label, style: context.type.body.copyWith(color: c.warning))
                    else if (t.isFailed)
                      const ZlBadge.failed(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
