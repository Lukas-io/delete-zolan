import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';

class SignupPinStep extends StatelessWidget {
  const SignupPinStep({super.key, required this.pad});

  final GlobalKey<ZlPinScaffoldState> pad;

  void _completed(String pin) {
    final controller = Get.find<SignupController>();
    controller.startPin(pin);
    controller.goNext();
  }

  @override
  Widget build(BuildContext context) {
    return ZlPinScaffold(
      key: pad,
      isEmbedded: true,
      showsKeypad: false,
      title: AuthSignupCopy.pinTitle,
      subtitle: AuthSignupCopy.pinSubtitle,
      length: SignupController.pinLength,
      onCompleted: _completed,
    );
  }
}
