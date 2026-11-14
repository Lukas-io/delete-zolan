import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/view/auth/widgets/signup_pin_pad.dart';

class SignupPinScreen extends StatefulWidget {
  const SignupPinScreen({super.key});

  @override
  State<SignupPinScreen> createState() => _SignupPinScreenState();
}

class _SignupPinScreenState extends State<SignupPinScreen> {
  final SignupController _controller = Get.find<SignupController>();
  final GlobalKey<SignupPinPadState> _pad = GlobalKey<SignupPinPadState>();

  Future<void> _completed(String pin) async {
    _controller.startPin(pin);
    await context.push(AuthRoutes.signupPinConfirm);
    _pad.currentState?.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SignupPinPad(
      key: _pad,
      step: SignupStep.pin,
      title: AuthSignupCopy.pinTitle,
      subtitle: AuthSignupCopy.pinSubtitle,
      length: SignupController.pinLength,
      onCompleted: _completed,
    );
  }
}
