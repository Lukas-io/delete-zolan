import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_wallet_card.dart';
import 'package:zolan/model/wallet/wallet.dart';

class HomeWalletSection extends StatelessWidget {
  const HomeWalletSection({super.key, required this.wallets, required this.ranked});

  final WalletController wallets;
  final List<Wallet> ranked;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          child: ZlSectionHeader(
            title: HomeCopy.wallet,
            action: Copy.seeAll,
            onAction: () => context.push(WalletRoutes.wallets),
          ),
        ),
        const SizedBox(height: ZlSpace.s3),
        SizedBox(
          height: ZlSize.walletCardHeight,
          child: Obx(() {
            final isHidden = wallets.isBalanceHidden.value;
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              itemCount: ranked.length,
              separatorBuilder: (_, _) => const SizedBox(width: ZlSpace.s2),
              itemBuilder: (context, index) {
                final wallet = ranked[index];
                return ZlWalletCard(
                  wallet: wallet,
                  isBalanceHidden: isHidden,
                  onTap: () => context.push(WalletRoutes.walletDetailOf(wallet.currency.code)),
                  onGetAccount: () => ZlMoneyNav.startGetAccount(context, wallet.currency),
                );
              },
            );
          }),
        ),
      ],
    );
  }
}
