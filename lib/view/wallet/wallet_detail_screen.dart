import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/controller/wallet/wallet_detail_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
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
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/view/wallet/widgets/wallet_request.dart';
import 'package:zolan/design/widgets/zl_transaction_row.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/l10n/zl_option_labels.dart';

class WalletDetailScreen extends StatefulWidget {
  const WalletDetailScreen({super.key});

  @override
  State<WalletDetailScreen> createState() => _WalletDetailScreenState();
}

class _WalletDetailScreenState extends State<WalletDetailScreen> {
  static const int _visibleTransactions = 5;

  final WalletController _wallets = Get.find<WalletController>();
  final WalletDetailController _detail = Get.find<WalletDetailController>();

  Future<void> _onAccountTap(Currency currency) async {
    if (_wallets.walletOf(currency).hasAccount) {
      context.push(_detailsRoute(currency));
      return;
    }
    await requestWallet(context, _wallets, currency);
  }

  String _detailsRoute(Currency currency) {
    return currency.isStablecoin
        ? WalletRoutes.walletAddressOf(currency.code)
        : WalletRoutes.accountDetailsOf(currency.code);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(),
      body: Obx(() {
        if (_wallets.state.value == LoadState.failed) {
          return ZlStateCard(
            title: context.strings.walletLoadFailed,
            onAction: _wallets.load,
            onRefresh: _wallets.load,
          );
        }
        final isLoading = _wallets.wallets.isEmpty;
        return ZlHandoff(
          value: isLoading,
          child: isLoading ? const ZlContentSpinner() : ZlPullRefresh(onRefresh: _detail.reload, child: _content()),
        );
      }),
    ).shielded('wallet_detail');
  }

  Widget _content() {
    final currency = _detail.currency;
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: ZlSpace.s8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Obx(
              () => _BalancePage(
                wallet: _wallets.walletOf(currency),
                isHidden: _wallets.isBalanceHidden.value,
                onToggleHidden: _wallets.toggleBalance,
                onAccountTap: () => _onAccountTap(currency),
              ),
            ),
          ).zlEnter(context),
          const SizedBox(height: ZlSpace.s6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Padding(
              padding: const EdgeInsets.only(bottom: ZlSpace.s8),
              child: Obx(() => _actions(currency, isActive: _wallets.walletOf(currency).hasAccount)),
            ),
          ).zlEnter(context, index: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
            child: Obx(() => _transactions(currency)),
          ).zlEnter(context, index: 2),
        ],
      ),
    );
  }

  Widget _actions(Currency currency, {required bool isActive}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: ZlSpace.s6,
      children: [
        ZlActionButton(
          icon: ZlIcons.arrowUpRight,
          label: context.strings.walletSend,
          isDimmed: !isActive,
          onTap: isActive ? () => ZlMoneyNav.startSend(context, currency: currency) : () => _onAccountTap(currency),
        ),
        if (currency.isFiat)
          ZlActionButton(
            icon: ZlIcons.minus,
            label: context.strings.walletWithdraw,
            isDimmed: !isActive,
            onTap: isActive
                ? () => ZlMoneyNav.startWithdraw(context, currency: currency)
                : () => _onAccountTap(currency),
          ),
        ZlActionButton(
          icon: ZlIcons.plus,
          label: context.strings.walletAdd,
          isDimmed: !isActive,
          onTap: isActive ? () => ZlMoneyNav.startAddMoney(context, currency: currency) : () => _onAccountTap(currency),
        ),
        ZlActionButton(
          icon: ZlIcons.convert,
          label: context.strings.walletConvert,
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
          title: context.strings.walletTransactions,
          action: context.strings.commonSeeAll,
          onAction: () => context.push(HomeRoutes.transactions),
        ),
        const SizedBox(height: ZlSpace.s4),
        if (records.isEmpty)
          ZlEmptyState(
            title: context.strings.commonEmptyTransactionsTitle,
            body: context.strings.commonEmptyTransactionsBody,
            padding: EdgeInsets.zero,
            height: ZlSize.emptyBlock,
          )
        else
          for (var i = 0; i < records.length; i++)
            ZlTransactionRow.wallet(
              transaction: records[i],
              perspective: currency,
              showsDivider: i < records.length - 1,
              onTap: () => context.push(HomeRoutes.transactionDetailOf(records[i].id)),
            ),
      ],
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

  static const double flagSize = 32;

  final Wallet wallet;
  final bool isHidden;
  final VoidCallback onToggleHidden;
  final ZlTapCallback onAccountTap;

  String _pillLabel(BuildContext context) {
    final details = wallet.accountDetails;
    if (details == null) return context.strings.walletAccountActionLabel(wallet.currency);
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
            ZlFlag.currency(wallet.currency, size: _BalancePage.flagSize),
            const SizedBox(width: ZlSpace.s2),
            Text(
              context.strings.walletBalanceOf(wallet.currency.code),
              style: context.type.bodyMedium.copyWith(color: c.inkSubtle),
            ),
            const SizedBox(width: ZlSpace.s2),
            Semantics(
              button: true,
              label: isHidden ? context.strings.commonShowBalance : context.strings.commonHideBalance,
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
                      _pillLabel(context),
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
