import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/home/home_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/guards/zl_verify_entry.dart';
import 'package:zolan/core/services/zl_support.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/view/business/kyb/kyb_verified_sheet.dart';
import 'package:zolan/view/home/widgets/home_balance_block.dart';
import 'package:zolan/view/home/widgets/home_banner.dart';
import 'package:zolan/view/home/widgets/first_deposit_sheet.dart';
import 'package:zolan/view/home/widgets/home_bar_actions.dart';
import 'package:zolan/view/home/widgets/home_kyc_card.dart';
import 'package:zolan/view/home/widgets/home_recent_section.dart';
import 'package:zolan/view/home/widgets/home_wallet_section.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

// TODO(design): N10 loading and error states for balances and transactions
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(
        showsBack: false,
        leadingTitle: true,
        bottom: Obx(() {
          final name = _home.greetingName;
          return Text(
            name.isEmpty ? context.strings.homeGreeting : '${context.strings.homeGreeting} $name',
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
            LoadState.loaded => _content(),
            LoadState.failed => ZlStateCard(onAction: _home.reload, onRefresh: _home.reload),
            _ => const ZlContentSpinner(),
          },
        );
      }),
    ).shielded('home');
  }

  Widget _content() {
    return ZlPullRefresh(
      onRefresh: _home.reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: ZlSpace.s4, bottom: ZlSpace.s6),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: HomeBalanceBlock(
              wallets: _wallets,
              total: _wallets.total.value ?? Money.zero(Currency.fromCode('USD')),
              onSend: _send,
              onAdd: _add,
              onConvert: _convert,
            ),
          ).zlEnter(context),
          Obx(() {
            if (!_home.showsVerifyCard) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: ZlSpace.s8 + ZlSpace.s2, left: ZlSpace.gutter, right: ZlSpace.gutter),
              child: HomeKycCard(kyc: _home.kyc, isBusiness: _session.isBusiness, onVerify: _verify),
            ).zlEnter(context, index: 1);
          }),
          const SizedBox(height: ZlSpace.group),
          HomeWalletSection(wallets: _wallets, ranked: _wallets.ranked).zlEnter(context, index: 2),
          Obx(() {
            if (!_home.kyc.canMoveMoney) return const SizedBox.shrink();
            return const Padding(
              padding: EdgeInsets.only(top: ZlSpace.group, left: ZlSpace.gutter, right: ZlSpace.gutter),
              child: HomeBanners(),
            );
          }).zlEnter(context, index: 3),
          const SizedBox(height: ZlSpace.group),
          HomeRecentSection(recent: _wallets.recent).zlEnter(context, index: 4),
        ],
      ),
    );
  }
}
