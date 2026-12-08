import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/wallet/withdraw_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/withdraw_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/view/home/widgets/receipt_share.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';

class WithdrawSuccessScreen extends StatelessWidget {
  const WithdrawSuccessScreen({super.key});

  String _body(WithdrawController withdraw) {
    final record = withdraw.result.value;
    final account = withdraw.selected.value;
    if (record == null || account == null) return WithdrawCopy.successBodyPlain;
    return WithdrawCopy.successBody(ZlFormat.money(record.amount), account.bankName, account.lastDigits);
  }

  @override
  Widget build(BuildContext context) {
    void finish() => ZlNav.go(context, HomeRoutes.home);
    final withdraw = Get.find<WithdrawController>();
    final isProcessing = withdraw.isProcessing.value;
    final record = withdraw.result.value;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) finish();
      },
      child: ZlResultScreen(
        art: const WalletArt(WalletArtKind.success),
        title: isProcessing ? WithdrawCopy.processingTitle : WithdrawCopy.successTitle,
        body: isProcessing ? WithdrawCopy.processingBody : _body(withdraw),
        primaryLabel: Copy.done,
        onPrimary: finish,
        secondaryLabel: record == null ? null : WithdrawCopy.shareReceipt,
        onSecondary: record == null ? null : () => shareReceipt(context, record),
      ),
    ).shielded('withdraw_success');
  }
}
