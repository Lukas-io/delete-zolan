import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/view/wallet/widgets/wallet_art.dart';

class ConvertSuccessScreen extends StatelessWidget {
  const ConvertSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void finish() => context.go(HomeRoutes.home);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) finish();
      },
      child: ZlResultScreen(
        art: const WalletArt(WalletArtKind.convert),
        title: WalletCopy.convertSuccessTitle,
        body: WalletCopy.convertSuccessBody,
        primaryLabel: WalletCopy.done,
        onPrimary: finish,
      ),
    ).shielded('convert_success');
  }
}
