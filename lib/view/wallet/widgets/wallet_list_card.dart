import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_amount.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/wallet/wallet.dart';

class WalletListCard extends StatelessWidget {
  const WalletListCard({
    super.key,
    required this.wallet,
    required this.isAvailable,
    required this.isBalanceHidden,
    required this.onOpen,
    required this.onRequest,
  });

  final Wallet wallet;
  final bool isAvailable;
  final bool isBalanceHidden;
  final VoidCallback onOpen;
  final ZlTapCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final currency = wallet.currency;
    final title = currency.accountTitle;
    final card = Container(
      padding: const EdgeInsets.all(ZlSpace.s4),
      decoration: BoxDecoration(
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(ZlRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ZlFlag.currency(currency),
              const SizedBox(width: ZlSpace.s2),
              Text(title, style: context.type.bodyMedium),
            ],
          ),
          const SizedBox(height: ZlSpace.s6),
          if (wallet.hasAccount) _active(context) else _inactive(context),
        ],
      ),
    );
    if (!wallet.hasAccount) return card;
    return Semantics(
      button: true,
      label: '$title, ${wallet.balance.formatted}',
      excludeSemantics: true,
      child: ZlPressable(onTap: onOpen, pressedScale: 0.98, child: card),
    );
  }

  Widget _active(BuildContext context) {
    final c = context.colors;
    final details = wallet.accountDetails!;
    final address = details.walletAddress;
    final reference = address != null
        ? ZlFormat.shortAddress(address, edge: 4)
        : ZlFormat.maskedAccount(details.accountNumber ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ZlAmount(money: wallet.balance, isHidden: isBalanceHidden, style: context.type.h5),
        const SizedBox(height: ZlSpace.s1),
        Row(
          children: [
            ZlIcon(address != null ? ZlIcons.wallet : ZlIcons.bank, size: 18, color: c.inkMuted),
            const SizedBox(width: ZlSpace.s2h),
            Text(reference, style: context.type.small.copyWith(color: c.inkSubtle)),
          ],
        ),
      ],
    );
  }

  Widget _inactive(BuildContext context) {
    final currency = wallet.currency;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          currency.isStablecoin
              ? context.strings.walletRequestWalletBody(currency.code)
              : context.strings.walletRequestAccountBody(currency.code),
          style: context.type.body.copyWith(color: context.colors.inkSubtle),
        ),
        const SizedBox(height: ZlSpace.s4),
        if (isAvailable)
          ZlButton(
            label: currency.isStablecoin
                ? context.strings.walletRequestWalletButton(currency.code)
                : context.strings.walletRequestAccountButton(currency.code),
            onPressed: onRequest,
            size: ZlButtonSize.compact,
            isBlock: false,
          )
        else
          ZlBadge(label: context.strings.walletComingSoon, tone: ZlBadgeTone.pending),
      ],
    );
  }
}
