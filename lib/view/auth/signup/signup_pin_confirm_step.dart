import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';

class SignupPinConfirmStep extends StatefulWidget {
  const SignupPinConfirmStep({super.key, required this.pad});

  final GlobalKey<ZlPinScaffoldState> pad;

  @override
  State<SignupPinConfirmStep> createState() => _SignupPinConfirmStepState();
}

class _SignupPinConfirmStepState extends State<SignupPinConfirmStep> {
  final SignupController _controller = Get.find<SignupController>();

  Future<void> _completed(String pin) async {
    final isSet = await _controller.confirmPin(pin);
    if (!mounted) return;
    if (isSet) ZlNav.go(context, AuthRoutes.signupSuccess);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ZlPinScaffold(
        key: widget.pad,
        isEmbedded: true,
        showsKeypad: false,
        title: context.strings.authSignupPinConfirmTitle,
        subtitle: context.strings.authSignupPinConfirmSubtitle,
        error: signupFieldText(context.strings, _controller.pinError.value),
        errorSignal: _controller.pinMismatches.value,
        isLoading: _controller.pinState.value == LoadState.loading,
        onChanged: _controller.clearPinError,
        onCompleted: _completed,
      ),
    );
  }
}
