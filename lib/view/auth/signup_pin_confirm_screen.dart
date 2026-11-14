import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/auth/widgets/signup_pin_pad.dart';

class SignupPinConfirmScreen extends StatefulWidget {
  const SignupPinConfirmScreen({super.key});

  @override
  State<SignupPinConfirmScreen> createState() => _SignupPinConfirmScreenState();
}

class _SignupPinConfirmScreenState extends State<SignupPinConfirmScreen> {
  final SignupController _controller = Get.find<SignupController>();
  final GlobalKey<SignupPinPadState> _pad = GlobalKey<SignupPinPadState>();

  Future<void> _completed(String pin) async {
    final isSet = await _controller.confirmPin(pin);
    if (!mounted) return;
    if (isSet) {
      context.go(AuthRoutes.signupSuccess);
      return;
    }
    if (_controller.pinError.value != null) return;
    ZlToast.error(_controller.failureMessage ?? AuthSignupCopy.genericError);
    _pad.currentState?.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SignupPinPad(
        key: _pad,
        step: SignupStep.pinConfirm,
        title: AuthSignupCopy.pinConfirmTitle,
        subtitle: AuthSignupCopy.pinConfirmSubtitle,
        length: SignupController.pinLength,
        error: _controller.pinError.value,
        errorSignal: _controller.pinMismatches.value,
        isLoading: _controller.pinState.value == LoadState.loading,
        onChanged: _controller.clearPinError,
        onCompleted: _completed,
      ),
    );
  }
}
