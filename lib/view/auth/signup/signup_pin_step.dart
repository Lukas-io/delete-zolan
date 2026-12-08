import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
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
      title: context.strings.authSignupPinTitle,
      subtitle: context.strings.authSignupPinSubtitle,
      onCompleted: _completed,
    );
  }
}
