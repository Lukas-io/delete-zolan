import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/view/common/result_art.dart';

class TwoFactorDoneScreen extends StatelessWidget {
  const TwoFactorDoneScreen({super.key});

  void _done(BuildContext context) {
    Navigator.of(context).popUntil((route) => route.settings.name == AccountRoutes.security);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: ZlResultScreen(
        title: context.strings.twoFactorEnabledTitle,
        body: context.strings.twoFactorEnabledBody,
        primaryLabel: context.strings.twoFactorDone,
        onPrimary: () async => _done(context),
        art: const ResultArt(ResultArt.check),
      ),
    );
  }
}
