import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_handoff.dart';
import 'package:zolan/design/motion/zl_morph.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/account_field.dart';
import 'package:zolan/core/services/zl_share.dart';
import 'package:zolan/view/wallet/widgets/bank_details_body.dart';

class AccountDetailsScreen extends StatefulWidget {
  const AccountDetailsScreen({super.key, required this.currency});

  final Currency currency;

  @override
  State<AccountDetailsScreen> createState() => _AccountDetailsScreenState();
}

class _AccountDetailsScreenState extends State<AccountDetailsScreen> {
  final WalletController _wallets = Get.find<WalletController>();

  @override
  void initState() {
    super.initState();
    if (_wallets.wallets.isEmpty) _wallets.load(isQuiet: true);
  }

  @override
  Widget build(BuildContext context) {
    return ZlSheet(
      title: WalletCopy.accountDetailsTitle(widget.currency),
      onClose: context.pop,
      child: Obx(() {
        final wallet = _wallets.walletOf(widget.currency);
        return ZlMorph(
          child: ZlHandoff(value: wallet.hasAccount, sizesToActive: true, child: _body(wallet)),
        );
      }),
    ).shielded('account_details');
  }

  Widget _body(Wallet wallet) {
    if (!wallet.hasAccount) return const SizedBox(height: 200, child: ZlContentSpinner());
    final fields = AccountField.of(wallet);
    return BankDetailsBody(
      fields: fields,
      actionLabel: WalletCopy.shareDetails,
      onAction: (origin) => ZlShare.text(shareTextOf(wallet, fields), origin: origin),
    );
  }
}
