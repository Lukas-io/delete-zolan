import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/add_money_controller.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/guards/zl_money_nav.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/account_field.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/view/wallet/widgets/account_details_body.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';
import 'package:zolan/view/wallet/widgets/wallet_art_sheet_body.dart';
import 'package:zolan/view/wallet/widgets/wallet_sheet_header.dart';

class AddMoneyScreen extends StatefulWidget {
  const AddMoneyScreen({super.key, this.currency = Currency.ngn});

  final Currency currency;

  @override
  State<AddMoneyScreen> createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  static const double _loadingHeight = 200;

  final AddMoneyController _add = Get.find<AddMoneyController>();

  @override
  void initState() {
    super.initState();
    _add.prepare(widget.currency);
  }

  void _verify() => context.pushReplacement(HomeRoutes.kyc);

  Future<void> _openBank() async {
    final wallet = _add.bankWallet;
    if (!wallet.hasAccount) return _requestAccount(wallet);
    _add.showBank();
  }

  Future<void> _openCrypto() async {
    final wallet = _add.cryptoWallet;
    if (!wallet.hasAccount) return _requestAccount(wallet);
    _add.showCrypto();
  }

  Future<void> _requestAccount(Wallet wallet) async {
    if (wallet.currency.isStablecoin) return _add.createAddress(wallet.currency);
    await ZlMoneyNav.startGetAccount(context, wallet.currency, replace: true);
  }

  Future<void> _confirmPaid() async {
    final isConfirmed = await _add.confirmPaid();
    if (isConfirmed && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return ZlSheet(
      onClose: context.pop,
      child: Obx(
        () => ZlMorph(
          child: ZlHandoff(value: _add.step.value, sizesToActive: true, child: _step(_add.step.value)),
        ),
      ),
    ).shielded('add_money');
  }

  Widget _step(AddMoneyStep step) {
    return switch (step) {
      AddMoneyStep.checking => const SizedBox(height: _loadingHeight, child: ZlContentSpinner()),
      AddMoneyStep.kyc => WalletArtSheetBody(
        art: WalletArtKind.verify,
        title: WalletCopy.kycIncompleteTitle,
        body: WalletCopy.kycBody,
        primaryLabel: WalletCopy.verify,
        onPrimary: _verify,
      ),
      AddMoneyStep.methods => _methods(),
      AddMoneyStep.bank => _bank(),
      AddMoneyStep.crypto => _crypto(),
    };
  }

  Widget _methods() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WalletSheetHeader(title: WalletCopy.addMoneyTitle, onClose: context.pop),
        _MethodRow(icon: ZlIcons.bank, label: WalletCopy.bankTransfer, onTap: _openBank),
        _MethodRow(icon: ZlIcons.card, label: WalletCopy.card, onTap: _add.showCardNotice),
        _MethodRow(icon: ZlIcons.wallet, label: WalletCopy.cryptoDeposit, onTap: _openCrypto),
      ],
    );
  }

  Widget _bank() {
    final wallet = _add.bankWallet;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WalletSheetHeader(title: WalletCopy.bankTransfer, onClose: context.pop),
        Obx(
          () => BankDetailsBody(
            fields: AccountField.bankTransfer(wallet),
            shareLabel: WalletCopy.iHavePaid,
            isShareLoading: _add.isConfirming.value,
            onShare: _confirmPaid,
          ),
        ),
      ],
    );
  }

  Widget _crypto() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WalletSheetHeader(title: WalletCopy.cryptoDeposit, onClose: context.pop),
        StablecoinDetailsBody(wallet: _add.cryptoWallet),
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
            Expanded(child: Text(label, style: context.type.bodyMedium)),
          ],
        ),
      ),
    );
  }
}
