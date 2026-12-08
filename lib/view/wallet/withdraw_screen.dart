import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/design/motion/zl_morph.dart';
import 'package:zolan/controller/wallet/withdraw_controller.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_empty_state.dart';
import 'package:zolan/design/widgets/zl_list.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/design/widgets/zl_state_card.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/bank_account.dart';
import 'package:zolan/view/wallet/widgets/wallet_method_row.dart';
import 'package:zolan/view/wallet/widgets/wallet_sheet_header.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class WithdrawScreen extends StatefulWidget {
  const WithdrawScreen({super.key});

  @override
  State<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends State<WithdrawScreen> {
  static const double _stateHeight = 220;
  static const double _logoSize = 44;
  static const double _logoRadius = 4;

  final WithdrawController _withdraw = Get.find<WithdrawController>();

  Future<void> _addAccount() async {
    final added = await context.push<bool>(WalletRoutes.addBankAccount);
    if (added == true) await _withdraw.loadAccounts(isQuiet: true);
  }

  void _choose(BankAccount account) {
    _withdraw.select(account);
    context.pushReplacement(WalletRoutes.withdrawAmountOf(_withdraw.currency.code, accountId: account.id));
  }

  @override
  Widget build(BuildContext context) {
    return ZlSheet(
      onClose: context.pop,
      child: Obx(
        () => ZlMorph(
          child: ZlHandoff(
            value: _withdraw.step.value,
            sizesToActive: true,
            scales: true,
            child: _step(_withdraw.step.value),
          ),
        ),
      ),
    ).shielded('withdraw');
  }

  Widget _step(WithdrawStep step) {
    return switch (step) {
      WithdrawStep.methods => _methods(),
      WithdrawStep.accounts => _accounts(),
    };
  }

  Widget _methods() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WalletSheetHeader(title: context.strings.withdrawTitle, onClose: context.pop),
        WalletMethodRow(icon: ZlIcons.bank, label: context.strings.withdrawBankTransfer, onTap: _withdraw.showAccounts),
      ],
    );
  }

  Widget _accounts() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WalletSheetHeader(title: context.strings.withdrawSelectAccountTitle, onClose: context.pop),
        Obx(() => _accountsBody()),
      ],
    );
  }

  Widget _accountsBody() {
    final state = _withdraw.state.value;
    final accounts = _withdraw.accounts;
    // TODO(design) N28: loading and error states of the saved bank account list
    if (state == LoadState.failed && accounts.isEmpty) {
      return SizedBox(
        height: _stateHeight,
        child: ZlStateCard(title: context.strings.withdrawAccountsFailed, onAction: _withdraw.loadAccounts),
      );
    }
    if (accounts.isEmpty && state != LoadState.loaded) {
      return const SizedBox(height: _stateHeight, child: ZlContentSpinner());
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (accounts.isEmpty)
          ZlEmptyState(
            title: context.strings.withdrawNoAccountTitle,
            body: context.strings.withdrawNoAccountBody,
            icon: ZlIcons.bank,
            height: _stateHeight,
          )
        else
          for (final account in accounts)
            ZlListRow(
              leading: const _BankLogo(size: _logoSize, radius: _logoRadius),
              title: account.maskedNumber,
              subtitle: account.accountName,
              onTap: () => _choose(account),
            ),
        const SizedBox(height: ZlSpace.s6),
        ZlButton(
          label: context.strings.withdrawAddAccount,
          leading: ZlIcons.plus,
          variant: accounts.isEmpty ? ZlButtonVariant.primary : ZlButtonVariant.gray,
          onPressed: _addAccount,
        ),
      ],
    );
  }
}

class _BankLogo extends StatelessWidget {
  const _BankLogo({required this.size, required this.radius});

  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    // TODO(design) N29: bank logos, a bank icon stands in
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: context.colors.fill, borderRadius: BorderRadius.circular(radius)),
      alignment: Alignment.center,
      child: ZlIcon(ZlIcons.bank, color: context.colors.brand),
    );
  }
}
