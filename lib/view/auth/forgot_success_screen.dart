import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/copy/auth_forgot_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';

class ForgotSuccessScreen extends StatelessWidget {
  const ForgotSuccessScreen({super.key});

  static const String _art = 'assets/images/auth/forgot_success.png';

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: ZlResultScreen(
        title: AuthForgotCopy.successTitle,
        body: AuthForgotCopy.successBody,
        primaryLabel: AuthForgotCopy.done,
        onPrimary: () => context.go(AuthRoutes.login),
        art: Image.asset(_art, width: ZlSize.resultArt, height: ZlSize.resultArt, excludeFromSemantics: true),
      ),
    );
  }
}
