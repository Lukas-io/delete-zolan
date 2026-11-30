import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/controller/wallet/wallet_detail_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_step_pager.dart';
import 'package:zolan/design/motion/zl_step_transition.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_action_button.dart';
import 'package:zolan/design/widgets/zl_amount.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_flag.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_page_dots.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_segmented.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/model/wallet/wallet_group.dart';
import 'package:zolan/view/wallet/widgets/account_created_sheet.dart';
import 'package:zolan/view/wallet/widgets/wallet_transaction_row.dart';

class WalletDetailScreen extends StatefulWidget {
  const WalletDetailScreen({super.key});

  @override
  State<WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends State<WalletDetailScreen> {
  static const int _visibleTransactions = 5;

  final WalletController _wallets = Get.find<WalletController>();
  final WalletDetailController _detail = Get.find<WalletDetailController>();
  final ValueNotifier<PageController?> _activePager = ValueNotifier<PageController?>(null);

  @override
  void dispose() {
    _activePager.dispose();
    super.dispose();
  }

  Future<void> _onAccountTap(Currency currency) async {
    if (_wallets.walletOf(currency).hasAccount) {
      context.push(_detailsRoute(currency));
      return;
    }
    if (currency.isStablecoin) return _createStablecoinAddress(currency);
    final created = await ZlMoneyNav.startGetAccount(context, currency);
    if (created == true && mounted) {
      await showWalletAccountCreatedSheet(context, body: WalletCopy.accountCreatedBody(currency));
    }
  }

  String _detailsRoute(Currency currency) {
    return currency.isStablecoin
        ? WalletRoutes.walletAddressOf(currency.code)
        : WalletRoutes.accountDetailsOf(currency.code);
  }

  Future<void> _createStablecoinAddress(Currency currency) async {
    final isAllowed = await ZlMoneyNav.allows(context, GuardedAction.createAccount);
    if (!isAllowed || !mounted) return;
    await _wallets.createAccount(currency);
    if (mounted) await showWalletAccountCreatedSheet(context, body: WalletCopy.addressCreatedBody(currency));
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(title: WalletCopy.walletsTitle),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Obx(
              () => ZlSegmented(
                labels: [for (final group in WalletGroup.values) group.label],
                index: _detail.group.value.index,
                onChanged: (index) => _detail.selectGroup(WalletGroup.values[index]),
              ),
            ),
          ),
          Expanded(
            child: Obx(() {
              final state = _wallets.state.value;
              if (state == LoadState.failed) {
                return ZlStateCard(title: WalletCopy.loadFailed, onAction: _wallets.load, onRefresh: _wallets.load);
              }
              final isLoading = _wallets.wallets.isEmpty;
              return ZlHandoff(
                value: isLoading,
                child: isLoading
                    ? const ZlContentSpinner()
                    : ZlPullRefresh(onRefresh: _detail.reload, child: _content()),
              );
            }),
          ),
        ],
      ),
    ).shielded('wallet_detail');
  }

  Widget _content() {
    return _SwipeAnywhere(pager: _activePager, child: _scrollingContent());
  }

  Widget _scrollingContent() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: ZlSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _BalanceSwitcher(detail: _detail, builder: _balancePager).zlEnter(context),
          const SizedBox(height: ZlSpace.s6),
          Center(
            child: Obx(() => ZlPageDots(count: _detail.group.value.currencies.length, index: _detail.page.value)),
          ),
          const SizedBox(height: ZlSpace.s6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Padding(
              padding: const EdgeInsets.only(bottom: ZlSpace.s8),
              child: Obx(() => _actions(_detail.currency, isActive: _wallets.walletOf(_detail.currency).hasAccount)),
            ),
          ).zlEnter(context, index: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Obx(
              () => ZlHandoff(value: _detail.currency, sizesToActive: true, child: _transactions(_detail.currency)),
            ),
          ).zlEnter(context, index: 2),
        ],
      ),
    );
  }

  Widget _balancePager(WalletGroup group) {
    return _BalancePager(
      key: ValueKey(group),
      group: group,
      initialPage: _detail.page.value,
      onPageChanged: _detail.setPage,
      activePager: _activePager,
      pageBuilder: (currency) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Obx(
          () => _BalancePage(
            wallet: _wallets.walletOf(currency),
            isHidden: _wallets.isBalanceHidden.value,
            onToggleHidden: _wallets.toggleBalance,
            onAccountTap: () => _onAccountTap(currency),
          ),
        ),
      ),
    );
  }

  Widget _actions(Currency currency, {required bool isActive}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        ZlActionButton(
          icon: ZlIcons.arrowUpRight,
          label: WalletCopy.send,
          isDimmed: !isActive,
          onTap: isActive ? () => ZlMoneyNav.startSend(context) : () => _onAccountTap(currency),
        ),
        // TODO(design) N33: Withdraw on the Stablecoin wallets, the drawn action row is the Cash one
        if (currency.isFiat)
          ZlActionButton(
            icon: ZlIcons.minus,
            label: WalletCopy.withdraw,
            isDimmed: !isActive,
            onTap: isActive
                ? () => ZlMoneyNav.startWithdraw(context, currency: currency)
                : () => _onAccountTap(currency),
          ),
        ZlActionButton(
          icon: ZlIcons.plus,
          label: WalletCopy.add,
          isDimmed: !isActive,
          onTap: isActive ? () => ZlMoneyNav.startAddMoney(context, currency: currency) : () => _onAccountTap(currency),
        ),
        ZlActionButton(
          icon: ZlIcons.convert,
          label: WalletCopy.convert,
          isDimmed: !isActive,
          onTap: isActive ? () => ZlMoneyNav.startConvert(context, currency: currency) : () => _onAccountTap(currency),
        ),
      ],
    );
  }

  Widget _transactions(Currency currency) {
    final records = _wallets.historyOf(currency).take(_visibleTransactions).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ZlSectionHeader(
          title: WalletCopy.transactions,
          action: Copy.seeAll,
          onAction: () => context.push(HomeRoutes.transactions),
        ),
        const SizedBox(height: ZlSpace.s4),
        if (records.isEmpty)
          const ZlEmptyState(
            title: Copy.emptyTransactionsTitle,
            body: Copy.emptyTransactionsBody,
            padding: EdgeInsets.zero,
            height: ZlSize.emptyBlock,
          )
        else
          for (var i = 0; i < records.length; i++)
            WalletTransactionRow(
              record: records[i],
              perspective: currency,
              showsDivider: i < records.length - 1,
              onTap: () => context.push(HomeRoutes.transactionDetailOf(records[i].id)),
            ),
      ],
    );
  }
}

class _BalanceSwitcher extends StatelessWidget {
  const _BalanceSwitcher({required this.detail, required this.builder});

  final WalletDetailController detail;
  final Widget Function(WalletGroup group) builder;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _BalancePager.height,
      child: Obx(() {
        final group = detail.group.value;
        return ZlStepPager(
          index: group.index,
          turn: ZlPageTurn.gentle,
          child: KeyedSubtree(key: ValueKey(group), child: builder(group)),
        );
      }),
    );
  }
}

class _BalancePager extends StatefulWidget {
  const _BalancePager({
    super.key,
    required this.group,
    required this.initialPage,
    required this.onPageChanged,
    required this.activePager,
    required this.pageBuilder,
  });

  static const double height = 124;
  static const double flagSize = 32;

  final WalletGroup group;
  final int initialPage;
  final ValueChanged<int> onPageChanged;
  final ValueNotifier<PageController?> activePager;
  final Widget Function(Currency currency) pageBuilder;

  @override
  State<_BalancePager> createState() => _BalancePagerState();
}

class _BalancePagerState extends State<_BalancePager> {
  late final PageController _controller = PageController(initialPage: widget.initialPage);

  @override
  void initState() {
    super.initState();
    widget.activePager.value = _controller;
  }

  @override
  void dispose() {
    if (widget.activePager.value == _controller) widget.activePager.value = null;
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencies = widget.group.currencies;
    return SizedBox(
      height: _BalancePager.height,
      child: PageView.builder(
        controller: _controller,
        itemCount: currencies.length,
        onPageChanged: widget.onPageChanged,
        itemBuilder: (context, index) =>
            ZlStepPage(controller: _controller, index: index, child: widget.pageBuilder(currencies[index])),
      ),
    );
  }
}

class _SwipeAnywhere extends StatefulWidget {
  const _SwipeAnywhere({required this.pager, required this.child});

  final ValueNotifier<PageController?> pager;
  final Widget child;

  @override
  State<_SwipeAnywhere> createState() => _SwipeAnywhereState();
}

class _SwipeAnywhereState extends State<_SwipeAnywhere> {
  Drag? _drag;

  void _start(DragStartDetails details) {
    final pager = widget.pager.value;
    if (pager == null || !pager.hasClients) return;
    _drag = pager.position.drag(details, () => _drag = null);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragStart: _start,
      onHorizontalDragUpdate: (details) => _drag?.update(details),
      onHorizontalDragEnd: (details) => _drag?.end(details),
      onHorizontalDragCancel: () => _drag?.cancel(),
      child: widget.child,
    );
  }
}

class _BalancePage extends StatelessWidget {
  const _BalancePage({
    required this.wallet,
    required this.isHidden,
    required this.onToggleHidden,
    required this.onAccountTap,
  });

  final Wallet wallet;
  final bool isHidden;
  final VoidCallback onToggleHidden;
  final ZlTapCallback onAccountTap;

  String get _pillLabel {
    final details = wallet.accountDetails;
    if (details == null) return wallet.currency.accountActionLabel;
    final address = details.walletAddress;
    return address != null ? ZlFormat.shortAddress(address, edge: 5) : (details.accountNumber ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ZlFlag.currency(wallet.currency, size: _BalancePager.flagSize),
            const SizedBox(width: ZlSpace.s2),
            Text(WalletCopy.balanceOf(wallet.currency), style: context.type.bodyMedium.copyWith(color: c.inkSubtle)),
            const SizedBox(width: ZlSpace.s2),
            Semantics(
              button: true,
              label: isHidden ? Copy.showBalance : Copy.hideBalance,
              excludeSemantics: true,
              child: ZlPressable.text(
                onTap: onToggleHidden,
                child: ZlIcon(isHidden ? ZlIcons.eyeOff : ZlIcons.eye, size: ZlSize.iconField, color: c.inkSubtle),
              ),
            ),
          ],
        ),
        const SizedBox(height: ZlSpace.s1),
        ZlAmount(money: wallet.balance, isHidden: isHidden, style: context.type.h2),
        const SizedBox(height: ZlSpace.s4),
        ZlAsyncTap(
          onTap: onAccountTap,
          builder: (context, isBusy, onTap) => ZlPressable(
            onTap: onTap,
            child: Container(
              height: ZlSize.chip,
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s4),
              decoration: ShapeDecoration(color: c.brandSoft, shape: const StadiumBorder()),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isBusy)
                    ZlSpinner(color: c.brand, size: ZlSize.iconField)
                  else
                    ZlIcon(ZlIcons.bank, size: ZlSize.iconField, color: c.brand),
                  const SizedBox(width: ZlSpace.s1h),
                  Flexible(
                    child: Text(
                      _pillLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.bodyMedium.copyWith(color: c.brand),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
