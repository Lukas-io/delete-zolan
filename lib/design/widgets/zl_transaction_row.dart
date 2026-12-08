import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/l10n/zl_transaction_titles.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_avatar.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_entry_row.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/transaction/transaction.dart';

class ZlTransactionRow extends StatelessWidget {
  const ZlTransactionRow.feed({super.key, required this.transaction, this.onTap, this.showsDivider = true})
    : perspective = null;

  const ZlTransactionRow.wallet({
    super.key,
    required this.transaction,
    required Currency this.perspective,
    this.onTap,
    this.showsDivider = true,
  });

  final TransactionRecord transaction;
  final Currency? perspective;
  final VoidCallback? onTap;
  final bool showsDivider;

  bool get _isWallet => perspective != null;

  bool get _isConversion => transaction.type == TransactionType.conversion;

  bool get _usesInitials {
    if (_isWallet) return !_isConversion && transaction.isCredit;
    return transaction.type == TransactionType.transfer || transaction.type == TransactionType.payment;
  }

  bool get _isCredit {
    if (_isWallet && _isConversion) return transaction.counterAmount?.currency == perspective;
    return transaction.isCredit;
  }

  Money get _main {
    if (_isWallet && _isConversion && _isCredit) return transaction.counterAmount!;
    return transaction.amount;
  }

  Money? get _walletSub {
    if (!_isWallet || !_isConversion) return null;
    return _isCredit ? transaction.amount : transaction.counterAmount;
  }

  String _title(BuildContext context) {
    final t = transaction;
    if (!_isWallet) return _usesInitials ? t.counterparty : context.strings.transactionTitle(t);
    return switch (t.type) {
      TransactionType.deposit => t.counterparty,
      TransactionType.conversion => context.strings.transactionTitle(t),
      _ => context.strings.transactionsToRecipient(t.counterparty),
    };
  }

  Widget get _avatar {
    final t = transaction;
    if (_isWallet && _isConversion) {
      final other = _isCredit ? t.amount.currency : t.counterAmount?.currency;
      return ZlAvatar(icon: ZlIcons.payment, badgeAsset: other?.flagAsset);
    }
    if (_usesInitials) return ZlAvatar(initials: ZlFormat.initials(t.counterparty));
    if (_isWallet) return const ZlAvatar(icon: ZlIcons.arrowUp);
    return ZlAvatar(icon: _iconOf(t.type));
  }

  static ZlIcons _iconOf(TransactionType type) => switch (type) {
    TransactionType.deposit => ZlIcons.arrowDown,
    TransactionType.withdrawal => ZlIcons.arrowUp,
    TransactionType.transfer => ZlIcons.arrowUpRight,
    TransactionType.conversion => ZlIcons.payment,
    TransactionType.payment => ZlIcons.card,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final t = transaction;
    final amountColor = t.isFailed ? c.inkSubtle : (t.isPending ? c.warning : (_isCredit ? c.success : c.danger));
    final title = _title(context);
    final signed = ZlFormat.signedMoney(_main, credit: _isCredit);
    final date = ZlFormat.ordinalDate(t.createdAt);
    final sub = _walletSub;
    return ZlEntryRow(
      avatar: _avatar,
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
            Text(
              context.strings.transactionsStatusLabel(t.status.name),
              style: context.type.body.copyWith(color: c.warning),
            ),
          ] else if (t.isFailed) ...[
            const SizedBox(height: ZlSpace.s1),
            const ZlBadge.failed(),
          ] else if (sub != null) ...[
            const SizedBox(height: ZlSpace.s1),
            Text(sub.formatted, style: context.type.body.copyWith(color: c.inkMuted)),
          ],
        ],
      ),
    );
  }
}
