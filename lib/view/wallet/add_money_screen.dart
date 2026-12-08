import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/design/motion/zl_morph.dart';
import 'package:zolan/controller/wallet/add_money_controller.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/wallet/account_field.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/guards/zl_verify_entry.dart';
import 'package:zolan/view/kyc/widgets/kyc_incomplete_sheet.dart';
import 'package:zolan/view/wallet/widgets/bank_details_body.dart';
import 'package:zolan/view/wallet/widgets/wallet_sheet_header.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key});

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  static const double _loadingHeight = 200;

  final AddMoneyController _add = Get.find<AddMoneyController>();

  Future<void> _openBank() async {
    if (!_add.isKycComplete) return _askToVerify();
    final wallet = _add.bankWallet;
    if (!wallet.hasAccount) {
      await ZlMoneyNav.startGetAccount(context, wallet.currency, replace: true);
      return;
    }
    _add.showBank();
  }

  void _confirmPaid() {
    context.pop();
    _add.confirmPaid();
  }

  Future<void> _askToVerify() async {
    if (_add.isBusiness) return ZlVerifyEntry.gate(context);
    final wantsVerify = await showKycIncompleteSheet(context);
    if (!wantsVerify || !mounted) return;
    context.pushReplacement(HomeRoutes.kyc);
  }

  @override
  Widget build(BuildContext context) {
    return ZlSheet(
      onClose: context.pop,
      child: Obx(
        () => ZlMorph(
          child: ZlHandoff(value: _add.step.value, sizesToActive: true, scales: true, child: _step(_add.step.value)),
        ),
      ),
    ).shielded('add_money');
  }

  Widget _step(AddMoneyStep step) {
    return switch (step) {
      AddMoneyStep.checking => const SizedBox(height: _loadingHeight, child: ZlContentSpinner()),
      AddMoneyStep.methods => _methods(),
      AddMoneyStep.bank => _bank(),
    };
  }

  Widget _methods() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WalletSheetHeader(title: context.strings.walletAddMoneyTitle, onClose: context.pop),
        _MethodRow(icon: ZlIcons.bank, label: context.strings.walletBankTransfer, onTap: _openBank),
      ],
    );
  }

  Widget _bank() {
    final wallet = _add.bankWallet;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WalletSheetHeader(title: context.strings.walletBankTransfer, onClose: context.pop),
        BankDetailsBody(
          fields: AccountField.bankTransfer(wallet),
          actionLabel: context.strings.walletIHavePaid,
          onAction: (_) => _confirmPaid(),
        ),
      ],
    );
  }
}

class _MethodRow extends StatelessWidget {
  const _MethodRow({required this.icon, required this.label, required this.onTap});

  final ZlIcons icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ZlPressable.row(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4),
        child: Row(
          children: [
            ZlIcon(icon, color: context.colors.brand),
            const SizedBox(width: ZlSpace.s3),
            Expanded(child: Text(label, style: context.type.bodyBold)),
          ],
        ),
      ),
    );
  }
}
