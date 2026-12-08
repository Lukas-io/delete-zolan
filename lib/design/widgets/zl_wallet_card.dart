import 'package:flutter/material.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/wallet/wallet.dart';

class ZlWalletCard extends StatelessWidget {
  const ZlWalletCard({
    super.key,
    required this.wallet,
    this.onTap,
    this.onGetAccount,
    this.isBalanceHidden = false,
    this.width = ZlSize.walletCardWidth,
    this.height = ZlSize.walletCardHeight,
  });

  final Wallet wallet;
  final VoidCallback? onTap;
  final VoidCallback? onGetAccount;
  final bool isBalanceHidden;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final account = wallet.accountDetails;
    final number = account?.accountNumber ?? account?.walletAddress;
    return Semantics(
      button: onTap != null,
      label: '${wallet.currency.code} ${wallet.balance.formatted}',
      child: ZlPressable(
        onTap: onTap,
        pressedScale: 0.98,
        child: Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(ZlSpace.s4),
          decoration: BoxDecoration(color: c.fill, borderRadius: BorderRadius.circular(ZlRadius.card)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ZlFlag.currency(wallet.currency),
                  const SizedBox(width: ZlSpace.s2),
                  Text(wallet.currency.code, style: context.type.bodyMedium.copyWith(color: Colors.black)),
                ],
              ),
              const SizedBox(height: ZlSpace.s8),
              Text(
                isBalanceHidden ? '••••••' : wallet.balance.formatted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.type.h5,
              ),
              const SizedBox(height: ZlSpace.s1),
              if (account == null)
                ZlPressable.text(
                  onTap: onGetAccount ?? onTap,
                  child: Text(
                    context.strings.commonGetAccount,
                    style: context.type.bodyMedium.copyWith(color: c.brand),
                  ),
                )
              else
                Row(
                  children: [
                    ZlIcon(ZlIcons.bank, size: 18, color: c.inkMuted),
                    const SizedBox(width: ZlSpace.s2h),
                    Text(
                      number == null ? '' : ZlFormat.maskedAccount(number),
                      style: context.type.small.copyWith(color: c.inkSubtle),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
