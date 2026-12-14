import 'package:flutter/material.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/view/common/result_art.dart';

class ForgotSuccessScreen extends StatelessWidget {
  const ForgotSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: ZlResultScreen(
        title: context.strings.authForgotSuccessTitle,
        body: context.strings.authForgotSuccessBody,
        primaryLabel: context.strings.commonDone,
        onPrimary: () => ZlNav.go(context, AuthRoutes.login),
        onBack: () => ZlNav.go(context, AuthRoutes.login),
        art: const ResultArt(ResultArt.check, size: ZlSize.resultArt),
      ),
    );
  }
}
