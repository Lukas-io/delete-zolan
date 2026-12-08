import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/controller/account/bank_accounts_controller.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_presence.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/bank_account.dart';
import 'package:zolan/view/common/zl_notice_listener.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

// TODO(design): N56 bank account list loading and error states
class BankAccountsScreen extends StatefulWidget {
  const BankAccountsScreen({super.key});

  @override
  State<BankAccountsScreen> createState() => _BankAccountsScreenState();
}

class _BankAccountsScreenState extends State<BankAccountsScreen> with ZlNoticeListener<BankAccountsScreen> {
  final BankAccountsController _controller = Get.find<BankAccountsController>();

  @override
  void initState() {
    super.initState();
    listenForNotices(_controller.notice);
  }

  Future<void> _add() async {
    final isAdded = await context.push<bool>(WalletRoutes.addBankAccount);
    if (isAdded == true) await _controller.load();
  }

  Future<void> _open(BankAccount account) async {
    final shouldRemove = await showZlSheet<bool>(
      context,
      title: context.strings.accountBankAccountsTitle,
      builder: (sheetContext) => _DetailSheet(account: account, onRemove: () => Navigator.of(sheetContext).pop(true)),
    );
    if (shouldRemove != true || !mounted) return;
    final isConfirmed = await showZlConfirmSheet(
      context,
      title: context.strings.accountRemoveBankAccountTitle,
      body: context.strings.accountRemoveBankAccountBody,
      confirmLabel: context.strings.commonRemove,
      isDestructive: true,
    );
    if (isConfirmed) await _controller.remove(account);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: context.strings.accountBankAccountsTitle),
      bottom: Obx(() {
        if (_controller.state.value != LoadState.loaded) return const SizedBox.shrink();
        return ZlButton(label: context.strings.withdrawAddAccount, leading: ZlIcons.plus, onPressed: _add);
      }),
      body: Obx(() {
        final state = _controller.state.value;
        return ZlHandoff(
          value: state,
          child: switch (state) {
            LoadState.loaded => _loaded(),
            LoadState.failed => ZlStateCard(title: context.strings.withdrawAccountsFailed, onAction: _controller.load),
            _ => const ZlContentSpinner(),
          },
        );
      }),
    );
  }

  Widget _loaded() {
    final items = _controller.items;
    if (items.isEmpty) {
      return ZlEmptyState(
        title: context.strings.withdrawNoAccountTitle,
        body: context.strings.withdrawNoAccountBody,
        icon: ZlIcons.bank,
        height: double.infinity,
      );
    }
    return ZlPullRefresh(
      onRefresh: _controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        children: [
          for (var i = 0; i < items.length; i++)
            KeyedSubtree(
              key: ValueKey(items[i].id),
              child: ZlPresence(
                isVisible: !_controller.removing.contains(items[i].id),
                axis: Axis.vertical,
                child: ZlListRow(
                  leading: const _BankLogo(),
                  title: items[i].maskedNumber,
                  subtitle: items[i].accountName,
                  onTap: () => _open(items[i]),
                ).zlEnter(context, index: i),
              ),
            ),
        ],
      ),
    );
  }
}

class _BankLogo extends StatelessWidget {
  const _BankLogo();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: ZlSize.leading,
      height: ZlSize.leading,
      decoration: BoxDecoration(color: c.fill, borderRadius: BorderRadius.circular(ZlRadius.md)),
      alignment: Alignment.center,
      child: ZlIcon(ZlIcons.bank, color: c.brand),
    );
  }
}

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({required this.account, required this.onRemove});

  final BankAccount account;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: _BankLogo()),
        const SizedBox(height: ZlSpace.s3),
        Text(
          '${account.accountNumber} | ${account.bankName}',
          textAlign: TextAlign.center,
          style: context.type.bodyBold,
        ),
        Text(
          account.accountName,
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: c.inkSubtle),
        ),
        const SizedBox(height: ZlSpace.s6),
        ZlButton(
          label: context.strings.accountRemoveBankAccount,
          variant: ZlButtonVariant.destructive,
          onPressed: onRemove,
        ),
      ],
    );
  }
}
