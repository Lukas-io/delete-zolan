import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_roll.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/zl_action_button.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/model/common/money.dart';

class HomeBalanceBlock extends StatelessWidget {
  const HomeBalanceBlock({
    super.key,
    required this.wallets,
    required this.total,
    required this.onSend,
    required this.onAdd,
    required this.onConvert,
  });

  final WalletController wallets;
  final Money total;
  final VoidCallback onSend;
  final VoidCallback onAdd;
  final VoidCallback onConvert;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _TotalLabel(wallets: wallets),
        const SizedBox(height: ZlSpace.s1),
        Obx(() {
          final text = wallets.isBalanceHidden.value ? context.strings.homeHiddenBalance : total.formatted;
          return ZlLargeTitle(
            text,
            align: ZlLargeTitleAlign.center,
            style: context.type.h2,
            stretches: false,
            child: ZlRoll(text: text, style: context.type.h2),
          );
        }),
        const SizedBox(height: ZlSpace.s6),
        Row(
          children: [
            Expanded(
              child: Center(
                child: ZlActionButton(icon: ZlIcons.arrowUpRight, label: context.strings.homeSend, onTap: onSend),
              ),
            ),
            Expanded(
              child: Center(
                child: ZlActionButton(
                  icon: ZlIcons.plus,
                  label: context.strings.homeAdd,
                  onTap: onAdd,
                  isPrimary: true,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: ZlActionButton(icon: ZlIcons.convert, label: context.strings.homeConvert, onTap: onConvert),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TotalLabel extends StatelessWidget {
  const _TotalLabel({required this.wallets});

  final WalletController wallets;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(context.strings.homeTotalBalance, style: context.type.body.copyWith(color: c.inkSubtle)),
        const SizedBox(width: ZlSpace.s2),
        Obx(() {
          final isHidden = wallets.isBalanceHidden.value;
          return Semantics(
            button: true,
            label: isHidden ? context.strings.commonShowBalance : context.strings.commonHideBalance,
            excludeSemantics: true,
            child: ZlPressable.text(
              onTap: () {
                ZlHaptics.toggled();
                wallets.toggleBalance();
              },
              child: ZlIcon(isHidden ? ZlIcons.eyeOff : ZlIcons.eye, size: ZlSize.iconField, color: c.inkSubtle),
            ),
          );
        }),
      ],
    );
  }
}
