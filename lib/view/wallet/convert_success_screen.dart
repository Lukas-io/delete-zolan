import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/wallet/convert_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';
import 'package:zolan/core/router/zl_nav.dart';

class ConvertSuccessScreen extends StatelessWidget {
  const ConvertSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void finish() => ZlNav.go(context, HomeRoutes.home);
    final isProcessing = Get.find<ConvertController>().isProcessing.value;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) finish();
      },
      child: ZlResultScreen(
        art: const WalletArt(WalletArtKind.convert),
        title: isProcessing ? StepUpCopy.convertProcessingTitle : WalletCopy.convertSuccessTitle,
        body: isProcessing ? StepUpCopy.convertProcessingBody : WalletCopy.convertSuccessBody,
        primaryLabel: Copy.done,
        onPrimary: finish,
      ),
    ).shielded('convert_success');
  }
}
