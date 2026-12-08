import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';

class SignupSuccessScreen extends StatelessWidget {
  const SignupSuccessScreen({super.key});

  static const String _artAsset = 'assets/images/auth/signup_pin_created.png';

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: ZlResultScreen(
        title: context.strings.authSignupSuccessTitle,
        body: context.strings.authSignupSuccessBody,
        primaryLabel: context.strings.commonDone,
        onPrimary: () => ZlNav.go(context, AuthRoutes.signupNotifications),
        art: Image.asset(_artAsset, width: ZlSize.resultArt, height: ZlSize.resultArt, excludeFromSemantics: true),
      ),
    );
  }
}
