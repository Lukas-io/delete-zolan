import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/home/home_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/router.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_presence.dart';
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
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/home/home_snapshot.dart';
import 'package:zolan/view/home/widgets/home_glow.dart';
import 'package:zolan/view/home/widgets/home_tx_row.dart';
import 'package:zolan/view/home/widgets/home_verify_banner.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _emptyHeight = 165;

  final HomeController _home = Get.find<HomeController>();
  bool _wasAway = false;

  @override
  void initState() {
    super.initState();
    ZolanRouter.router.routerDelegate.addListener(_onRouteChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _home.reload();
      Get.find<ZlMoneyGuard>().prefetch();
    });
  }

  @override
  void dispose() {
    ZolanRouter.router.routerDelegate.removeListener(_onRouteChanged);
    super.dispose();
  }

  void _onRouteChanged() {
    final isHome = ZolanRouter.router.routerDelegate.currentConfiguration.uri.path == HomeRoutes.home;
    if (isHome && _wasAway) _home.reload();
    _wasAway = !isHome;
  }

  Future<void> _open(String route) async {
    await context.push(route);
    if (mounted) await _home.reload();
  }

  Future<void> _openKyc() async {
    await _open(HomeRoutes.kyc);
    Get.find<ZlMoneyGuard>().invalidate();
  }

  Future<void> _reloadAfter(Future<void> action) async {
    await action;
    if (mounted) await _home.reload();
  }

  void _send() => ZlMoneyNav.startSend(context);

  void _add() => _reloadAfter(ZlMoneyNav.startAddMoney(context));

  void _convert() => _reloadAfter(ZlMoneyNav.startConvert(context));

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(
        showsBack: false,
        leadingTitle: true,
        bottom: Obx(() {
          final name = _home.firstName.value;
          return Text(
            name.isEmpty ? HomeCopy.greeting : '${HomeCopy.greeting} $name',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.type.h6,
          );
        }),
        trailing: _BellButton(home: _home, onTap: () => _open(HomeRoutes.notifications)),
      ),
      body: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.none,
        children: [
          const HomeGlow(),
          Obx(() {
            final state = _home.state.value;
            final snapshot = _home.snapshot.value;
            final phase = snapshot != null ? LoadState.loaded : state;
            return ZlHandoff(
              value: phase,
              child: switch (phase) {
                LoadState.loaded => _content(snapshot!),
                LoadState.failed => ZlStateCard(onAction: () => _home.load(force: true), onRefresh: _home.reload),
                _ => const ZlContentSpinner(),
              },
            );
          }),
        ],
      ),
    ).shielded('home');
  }

  Widget _content(HomeSnapshot snapshot) {
    return ZlPullRefresh(
      onRefresh: _home.reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: ZlSpace.s4, bottom: ZlSpace.s6),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: _BalanceBlock(home: _home, snapshot: snapshot, onSend: _send, onAdd: _add, onConvert: _convert),
          ).zlEnter(context),
          const SizedBox(height: ZlSpace.group),
          _walletSection(snapshot).zlEnter(context, index: 1),
          Obx(() {
            final status = _home.kycStatus.value;
            if (status.isVerified) return const SizedBox.shrink();
            final isPending = status == KycStatus.pending;
            return Padding(
              padding: const EdgeInsets.only(top: ZlSpace.group, left: ZlSpace.gutter, right: ZlSpace.gutter),
              child: HomeVerifyBanner(
                title: isPending ? KycStatus.pending.label : HomeCopy.startVerification,
                body: isPending ? HomeCopy.kycPendingBody : HomeCopy.startVerificationBody,
                onTap: _openKyc,
              ),
            ).zlEnter(context, index: 2);
          }),
          const SizedBox(height: ZlSpace.group),
          _recentSection(snapshot).zlEnter(context, index: 3),
        ],
      ),
    );
  }

  Widget _walletSection(HomeSnapshot snapshot) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          child: ZlSectionHeader(
            title: HomeCopy.wallet,
            action: Copy.seeAll,
            onAction: () => _open(WalletRoutes.wallets),
          ),
        ),
        const SizedBox(height: ZlSpace.s3),
        SizedBox(
          height: ZlSize.walletCardHeight,
          child: Obx(() {
            final isHidden = _home.isBalanceHidden.value;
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
                  onTap: () => _open(WalletRoutes.walletDetailOf(wallet.currency.code)),
                  onGetAccount: () => _reloadAfter(ZlMoneyNav.startGetAccount(context, wallet.currency)),
                );
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _recentSection(HomeSnapshot snapshot) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ZlSectionHeader(
            title: HomeCopy.recentTransactions,
            action: Copy.seeAll,
            onAction: () => _open(HomeRoutes.transactions),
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
              HomeTxRow(
                transaction: snapshot.recent[i],
                showsDivider: i < snapshot.recent.length - 1,
                onTap: () => _open(HomeRoutes.transactionDetailOf(snapshot.recent[i].id)),
              ),
        ],
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.home, required this.onTap});

  final HomeController home;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: HomeCopy.notificationsTitle,
      excludeSemantics: true,
      child: ZlPressable.text(
        onTap: onTap,
        child: SizedBox.square(
          dimension: ZlSize.leading,
          child: Align(
            alignment: Alignment.centerRight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                ZlIcon(ZlIcons.bell, size: ZlSize.iconBar, color: c.ink),
                Positioned(
                  right: 1,
                  top: 1,
                  child: Obx(() {
                    final hasUnread = (home.snapshot.value?.unreadCount ?? 0) > 0;
                    return ZlPresence(
                      isVisible: hasUnread,
                      child: Container(
                        width: ZlSpace.s2,
                        height: ZlSpace.s2,
                        decoration: BoxDecoration(color: c.dangerAction, shape: BoxShape.circle),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BalanceBlock extends StatelessWidget {
  const _BalanceBlock({
    required this.home,
    required this.snapshot,
    required this.onSend,
    required this.onAdd,
    required this.onConvert,
  });

  final HomeController home;
  final HomeSnapshot snapshot;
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
              final isHidden = home.isBalanceHidden.value;
              return Semantics(
                button: true,
                label: isHidden ? Copy.showBalance : Copy.hideBalance,
                excludeSemantics: true,
                child: ZlPressable.text(
                  onTap: () {
                    ZlHaptics.toggled();
                    home.toggleBalance();
                  },
                  child: ZlIcon(isHidden ? ZlIcons.eyeOff : ZlIcons.eye, size: ZlSize.iconField, color: c.inkSubtle),
                ),
              );
            }),
          ],
        ),
        const SizedBox(height: ZlSpace.s1),
        Obx(() {
          final text = home.isBalanceHidden.value ? HomeCopy.hiddenBalance : snapshot.total.formatted;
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
