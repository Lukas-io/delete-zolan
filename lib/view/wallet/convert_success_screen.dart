import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/wallet/convert_controller.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/services/zl_flow_origin.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/view/common/transaction_processing_screen.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';

class ConvertSuccessScreen extends StatelessWidget {
  const ConvertSuccessScreen({super.key});

  String _body(BuildContext context, ConvertController convert) {
    final record = convert.result.value;
    final received = record?.counterAmount;
    if (record == null || received == null) return context.strings.convertSuccessBodyPlain;
    return context.strings.convertSuccessBody(ZlFormat.money(record.amount), ZlFormat.money(received));
  }

  @override
  Widget build(BuildContext context) {
    void finish() => ZlFlowOrigin.finish(context, HomeRoutes.home);
    final convert = Get.find<ConvertController>();
    final isProcessing = convert.isProcessing.value;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) finish();
      },
      child: isProcessing
          ? TransactionProcessingScreen(onDone: finish)
          : ZlResultScreen(
              art: const WalletArt(WalletArtKind.convert),
              title: context.strings.convertSuccessTitle,
              body: _body(context, convert),
              primaryLabel: context.strings.commonDone,
              onPrimary: finish,
            ),
    ).shielded('convert_success');
  }
}
