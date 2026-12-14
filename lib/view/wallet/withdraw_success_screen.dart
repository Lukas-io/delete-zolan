import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/wallet/withdraw_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/services/zl_flow_origin.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/view/common/transaction_processing_screen.dart';
import 'package:zolan/view/home/widgets/receipt_share.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';

class WithdrawSuccessScreen extends StatelessWidget {
  const WithdrawSuccessScreen({super.key});

  String _body(BuildContext context, WithdrawController withdraw) {
    final record = withdraw.result.value;
    final account = withdraw.selected.value;
    if (record == null || account == null) return context.strings.withdrawSuccessBodyPlain;
    return context.strings.withdrawSuccessBody(ZlFormat.money(record.amount), account.bankName, account.lastDigits);
  }

  @override
  Widget build(BuildContext context) {
    void finish() => ZlFlowOrigin.finish(context, HomeRoutes.home);
    final withdraw = Get.find<WithdrawController>();
    final isProcessing = withdraw.isProcessing.value;
    final record = withdraw.result.value;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) finish();
      },
      child: isProcessing
          ? TransactionProcessingScreen(onDone: finish)
          : ZlResultScreen(
              art: const WalletArt(WalletArtKind.success),
              title: context.strings.withdrawSuccessTitle,
              body: _body(context, withdraw),
              primaryLabel: context.strings.commonDone,
              onPrimary: finish,
              secondaryLabel: record == null ? null : context.strings.withdrawShareReceipt,
              onSecondary: record == null ? null : () => shareReceipt(context, context, record),
            ),
    ).shielded('withdraw_success');
  }
}
