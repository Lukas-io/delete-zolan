import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/two_factor_controller.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/view/account/two_factor/authenticator_code_view.dart';

class TwoFactorCodeScreen extends StatelessWidget {
  const TwoFactorCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthenticatorCodeView(
      entry: Get.find<TwoFactorController>(),
      onVerified: (context) => context.pushReplacement(AccountRoutes.twoFactorDone),
    );
  }
}
