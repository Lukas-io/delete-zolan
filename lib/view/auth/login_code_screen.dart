import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/login_controller.dart';
import 'package:zolan/view/account/two_factor/authenticator_code_view.dart';
import 'package:zolan/view/auth/widgets/sign_in_completion.dart';

class LoginCodeScreen extends StatelessWidget {
  const LoginCodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LoginController>();
    return AuthenticatorCodeView(entry: controller, onVerified: (context) => completeSignIn(context, controller));
  }
}
