import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/home/home_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/guards/zl_verify_entry.dart';
import 'package:zolan/core/services/zl_support.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_roll.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_large_title.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_action_button.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/design/widgets/zl_wallet_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/view/business/kyb/kyb_verified_sheet.dart';
import 'package:zolan/view/home/widgets/home_banner.dart';
import 'package:zolan/view/home/widgets/first_deposit_sheet.dart';
import 'package:zolan/view/home/widgets/home_bar_actions.dart';
import 'package:zolan/view/home/widgets/home_kyc_card.dart';
import 'package:zolan/design/widgets/zl_transaction_row.dart';

// TODO(design): N10 loading and error states for balances and transactions
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _emptyHeight = 165;

  final HomeController _home = Get.find<HomeController>();
  final WalletController _wallets = Get.find<WalletController>();
  final SessionController _session = Get.find<SessionController>();

  StreamSubscription<void>? _kybVerified;

  @override
  void initState() {
    super.initState();
    _kybVerified = _home.kybVerified.listen((_) => _showKybVerified());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<ZlMoneyGuard>().prefetch();
      _loadAndOffer();
    });
  }

  @override
  void dispose() {
    _kybVerified?.cancel();
    super.dispose();
  }

  void _showKybVerified() {
    if (mounted && ModalRoute.of(context)?.isCurrent == true) showKybVerifiedSheet(context);
  }

  Future<void> _loadAndOffer() async {
    await _home.reload();
    if (!mounted || !await _home.takeFirstDepositOffer() || !mounted) return;
    final wantsToFund = await showFirstDepositSheet(context);
    if (wantsToFund && mounted) _add();
  }

  Future<void> _verify() async {
    await ZlVerifyEntry.open(context);
    if (!mounted) return;
    await _home.reload();
    // TODO(suggest): ZlMoneyGuard should listen to SessionController.user instead of being invalidated here
    Get.find<ZlMoneyGuard>().invalidate();
  }

  void _openRewards() => context.push(HomeRoutes.rewards);

  void _openSupport() => ZlSupport.open();

  void _send() => ZlMoneyNav.startSend(context);

  void _add() => ZlMoneyNav.startAddMoney(context);

  void _convert() => ZlMoneyNav.startConvert(context);

  _HomeData _data() => _HomeData(
    total: _wallets.total.value ?? Money.zero(Currency.fromCode('USD')),
    wallets: _wallets.ranked,
    recent: _wallets.recent,
  );

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(
        showsBack: false,
        leadingTitle: true,
        bottom: Obx(() {
          final name = _home.greetingName;
          return Text(
            name.isEmpty ? HomeCopy.greeting : '${HomeCopy.greeting} $name',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.h6,
          );
        }),
        trailing: Obx(
          () => HomeBarActions(
            hasUnread: _home.unreadCount.value > 0,
            onRewards: _openRewards,
            onSupport: _openSupport,
            onNotifications: () => context.push(HomeRoutes.notifications),
          ),
        ),
      ),
      body: Obx(() {
        final phase = _home.phase;
        return ZlHandoff(
          value: phase,
          child: switch (phase) {
            LoadState.loaded => _content(_data()),
            LoadState.failed => ZlStateCard(onAction: _home.reload, onRefresh: _home.reload),
            _ => const ZlContentSpinner(),
          },
        );
      }),
    ).shielded('home');
  }

  Widget _content(_HomeData snapshot) {
    return ZlPullRefresh(
      onRefresh: _home.reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: ZlSpace.s4, bottom: ZlSpace.s6),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: _BalanceBlock(
              wallets: _wallets,
              snapshot: snapshot,
              onSend: _send,
              onAdd: _add,
              onConvert: _convert,
            ),
          ).zlEnter(context),
          Obx(() {
            if (!_home.showsVerifyCard) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: ZlSpace.group, left: ZlSpace.gutter, right: ZlSpace.gutter),
              child: HomeKycCard(kyc: _home.kyc, isBusiness: _session.isBusiness, onVerify: _verify),
            ).zlEnter(context, index: 1);
          }),
          const SizedBox(height: ZlSpace.group),
          _walletSection(snapshot).zlEnter(context, index: 2),
          Obx(() {
            if (!_home.kyc.canMoveMoney) return const SizedBox.shrink();
            return const Padding(
              padding: EdgeInsets.only(top: ZlSpace.group, left: ZlSpace.gutter, right: ZlSpace.gutter),
              child: HomeBanners(),
            );
          }).zlEnter(context, index: 3),
          const SizedBox(height: ZlSpace.group),
          _recentSection(snapshot).zlEnter(context, index: 4),
        ],
      ),
    );
  }

  Widget _walletSection(_HomeData snapshot) {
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
            final isHidden = _wallets.isBalanceHidden.value;
            return ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              itemCount: snapshot.wallets.length,
              separatorBuilder: (_, _) => const SizedBox(width: ZlSpace.s2),
              itemBuilder: (context, index) {
                final wallet = snapshot.wallets[index];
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

  Widget _recentSection(_HomeData snapshot) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZlSectionHeader(
            title: HomeCopy.recentTransactions,
            action: Copy.seeAll,
            onAction: () => context.push(HomeRoutes.transactions),
          ),
          SizedBox(height: snapshot.recent.isEmpty ? ZlSpace.s4 : 0),
          if (snapshot.recent.isEmpty)
            const SizedBox(
              height: _emptyHeight,
              child: ZlEmptyState(
                title: Copy.emptyTransactionsTitle,
                body: Copy.emptyTransactionsBody,
                padding: EdgeInsets.zero,
              ),
            )
          else
            for (var i = 0; i < snapshot.recent.length; i++)
              ZlTransactionRow.feed(
                transaction: snapshot.recent[i],
                showsDivider: i < snapshot.recent.length - 1,
                onTap: () => context.push(HomeRoutes.transactionDetailOf(snapshot.recent[i].id)),
              ),
        ],
      ),
    );
  }
}

class _BalanceBlock extends StatelessWidget {
  const _BalanceBlock({
    required this.wallets,
    required this.snapshot,
    required this.onSend,
    required this.onAdd,
    required this.onConvert,
  });

  final WalletController wallets;
  final _HomeData snapshot;
  final VoidCallback onSend;
  final VoidCallback onAdd;
  final VoidCallback onConvert;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(HomeCopy.totalBalance, style: context.type.body.copyWith(color: c.inkSubtle)),
            const SizedBox(width: ZlSpace.s2),
            Obx(() {
              final isHidden = wallets.isBalanceHidden.value;
              return Semantics(
                button: true,
                label: isHidden ? Copy.showBalance : Copy.hideBalance,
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
        ),
        const SizedBox(height: ZlSpace.s1),
        Obx(() {
          final text = wallets.isBalanceHidden.value ? HomeCopy.hiddenBalance : snapshot.total.formatted;
          return ZlLargeTitle(
            text,
            align: ZlLargeTitleAlign.center,
            style: context.type.h2,
            stretches: false,
            child: ZlRoll(text: text, style: context.type.h2),
          );
        }),
        const SizedBox(height: ZlSpace.s4),
        Row(
          children: [
            Expanded(
              child: Center(
                child: ZlActionButton(icon: ZlIcons.arrowUpRight, label: HomeCopy.send, onTap: onSend),
              ),
            ),
            Expanded(
              child: Center(
                child: ZlActionButton(icon: ZlIcons.plus, label: HomeCopy.add, onTap: onAdd, isPrimary: true),
              ),
            ),
            Expanded(
              child: Center(
                child: ZlActionButton(icon: ZlIcons.convert, label: HomeCopy.convert, onTap: onConvert),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HomeData {
  const _HomeData({required this.total, required this.wallets, required this.recent});

  final Money total;
  final List<Wallet> wallets;
  final List<TransactionRecord> recent;
}
