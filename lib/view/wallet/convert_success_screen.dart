import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/wallet/convert_controller.dart';
import 'package:zolan/core/copy/convert_copy.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';

class ConvertSuccessScreen extends StatelessWidget {
  const ConvertSuccessScreen({super.key});

  String _body(ConvertController convert) {
    final record = convert.result.value;
    final received = record?.counterAmount;
    if (record == null || received == null) return ConvertCopy.successBodyPlain;
    return ConvertCopy.successBody(ZlFormat.money(record.amount), ZlFormat.money(received));
  }

  @override
  Widget build(BuildContext context) {
    void finish() => ZlNav.go(context, HomeRoutes.home);
    final convert = Get.find<ConvertController>();
    final isProcessing = convert.isProcessing.value;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) finish();
      },
      child: ZlResultScreen(
        art: const WalletArt(WalletArtKind.convert),
        title: isProcessing ? StepUpCopy.convertProcessingTitle : ConvertCopy.successTitle,
        body: isProcessing ? StepUpCopy.convertProcessingBody : _body(convert),
        primaryLabel: Copy.done,
        onPrimary: finish,
      ),
    ).shielded('convert_success');
  }
}
