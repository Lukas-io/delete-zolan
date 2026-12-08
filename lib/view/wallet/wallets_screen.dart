import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/controller/wallet/wallets_list_controller.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_segmented.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/model/wallet/wallet_group.dart';
import 'package:zolan/view/wallet/widgets/wallet_list_card.dart';
import 'package:zolan/view/wallet/widgets/wallet_request.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/l10n/zl_option_labels.dart';

class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final wallets = Get.find<WalletController>();
    final list = Get.find<WalletsListController>();
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.walletWalletsTitle),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Obx(
              () => ZlSegmented(
                labels: [for (final group in WalletGroup.values) context.strings.walletGroupLabel(group)],
                index: list.group.value.index,
                onChanged: (index) => list.selectGroup(WalletGroup.values[index]),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              if (wallets.state.value == LoadState.failed && wallets.wallets.isEmpty) {
                return ZlStateCard(
                  title: context.strings.walletLoadFailed,
                  onAction: wallets.load,
                  onRefresh: wallets.load,
                );
              }
              final isLoading = wallets.wallets.isEmpty;
              return ZlHandoff(
                value: isLoading,
                child: isLoading
                    ? const ZlContentSpinner()
                    : ZlPullRefresh(
                        onRefresh: list.reload,
                        child: _Cards(wallets: wallets, list: list),
                      ),
              );
            }),
          ),
        ],
      ),
    ).shielded('wallets');
  }
}

class _Cards extends StatelessWidget {
  const _Cards({required this.wallets, required this.list});

  final WalletController wallets;
  final WalletsListController list;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final group = list.group.value;
      final isHidden = wallets.isBalanceHidden.value;
      return ZlHandoff(
        value: group,
        child: ListView.separated(
          key: ValueKey(group),
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s4, ZlSpace.gutter, ZlSpace.s6),
          itemCount: group.currencies.length,
          separatorBuilder: (_, _) => const SizedBox(height: ZlSpace.s3),
          itemBuilder: (context, index) {
            final Currency currency = group.currencies[index];
            final Wallet wallet = wallets.walletOf(currency);
            return WalletListCard(
              wallet: wallet,
              isAvailable: list.isAvailable(currency),
              isBalanceHidden: isHidden,
              onOpen: () => context.push(WalletRoutes.walletDetailOf(currency.code)),
              onRequest: () => requestWallet(context, wallets, currency),
            );
          },
        ),
      );
    });
  }
}
