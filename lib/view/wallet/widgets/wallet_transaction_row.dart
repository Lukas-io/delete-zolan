import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/transaction/transaction.dart';

class WalletTransactionRow extends StatelessWidget {
  const WalletTransactionRow({
    super.key,
    required this.record,
    required this.perspective,
    this.onTap,
    this.showsDivider = true,
  });

  final TransactionRecord record;
  final Currency perspective;
  final VoidCallback? onTap;
  final bool showsDivider;

  bool get _isConversion => record.type == TransactionType.conversion;

  bool get _isCredit => _isConversion ? record.counterAmount?.currency == perspective : record.isCredit;

  Money get _main => _isConversion && _isCredit ? record.counterAmount! : record.amount;

  Money? get _sub => !_isConversion ? null : (_isCredit ? record.amount : record.counterAmount);

  String get _title => switch (record.type) {
    TransactionType.deposit => record.counterparty,
    TransactionType.conversion => '${record.amount.currency.code} TO ${record.counterAmount?.currency.code ?? ''}',
    _ => 'To ${record.counterparty}',
  };

  Widget _avatar() {
    if (_isConversion) {
      final other = _isCredit ? record.amount.currency : record.counterAmount?.currency;
      return ZlAvatar(icon: ZlIcons.payment, badgeAsset: other?.flagAsset);
    }
    if (record.isCredit) return ZlAvatar(initials: ZlFormat.initials(record.counterparty));
    return const ZlAvatar(icon: ZlIcons.arrowUp);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final amountColor = record.isFailed ? c.inkSubtle : (_isCredit ? c.success : c.danger);
    final sub = _sub;
    final row = Row(
      children: [
        _avatar(),
        const SizedBox(width: ZlSpace.s3),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium),
                        const SizedBox(height: ZlSpace.s1),
                        Text(
                          ZlFormat.ordinalDate(record.createdAt),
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
                        ZlFormat.signedMoney(_main, credit: _isCredit),
                        style: context.type.bodyBold.copyWith(color: amountColor),
                      ),
                      const SizedBox(height: ZlSpace.s1),
                      if (record.isPending)
                        Text(record.status.label, style: context.type.body.copyWith(color: c.warning))
                      else if (record.isFailed)
                        const ZlBadge.failed()
                      else if (sub != null)
                        Text(sub.formatted, style: context.type.body.copyWith(color: c.inkMuted)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
    final body = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ZlSize.row),
      child: row,
    );
    return onTap == null ? body : ZlPressable.row(onTap: onTap, child: body);
  }
}
