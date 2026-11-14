import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/auth/widgets/auth_resend_line.dart';
import 'package:zolan/view/auth/widgets/signup_scaffold.dart';
import 'package:zolan/view/auth/widgets/signup_shake.dart';

class SignupOtpScreen extends StatefulWidget {
  const SignupOtpScreen({super.key});

  @override
  State<SignupOtpScreen> createState() => _SignupOtpScreenState();
}

class _SignupOtpScreenState extends State<SignupOtpScreen> {
  final SignupController _controller = Get.find<SignupController>();
  final TextEditingController _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    _request();
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _request() async {
    final isSent = await _controller.requestOtp();
    if (!mounted || isSent) return;
    ZlToast.error(_controller.failureMessage ?? AuthSignupCopy.genericError);
  }

  Future<void> _resend() async {
    _controller.clearOtpError();
    _code.clear();
    final isSent = await _controller.resendOtp();
    if (!mounted) return;
    if (isSent) {
      ZlToast.success(AuthSignupCopy.resendSent);
      return;
    }
    if (_controller.resendRemaining.value == 0) {
      ZlToast.error(_controller.failureMessage ?? AuthSignupCopy.genericError);
    }
  }

  Future<void> _verify(String code) async {
    if (_controller.otpState.value == LoadState.loading) return;
    final isValid = await _controller.verifyOtp(code);
    if (!mounted) return;
    if (isValid) {
      await context.push(AuthRoutes.signupPhone);
      return;
    }
    ZlToast.error(_controller.failureMessage ?? AuthSignupCopy.invalidCode);
    await Future<void>.delayed(ZlMotion.morph);
    if (mounted) _code.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      step: SignupStep.otp,
      title: AuthSignupCopy.otpTitle,
      subtitle: AuthSignupCopy.otpSubtitle(_controller.email.value.trim()),
      children: [
        Obx(
          () => SignupShake(
            signal: _controller.otpFailures.value,
            child: ZlOtpInput(
              length: SignupController.otpLength,
              controller: _code,
              error: _controller.otpError.value,
              onChanged: (_) => _controller.clearOtpError(),
              onCompleted: _verify,
            ),
          ),
        ),
        Obx(
          () => AuthResendLine(
            prompt: AuthSignupCopy.resendPrompt,
            action: AuthSignupCopy.resendAction,
            onResend: _resend,
            countdown: _controller.resendRemaining.value > 0
                ? AuthSignupCopy.resendCountdown(_controller.resendRemaining.value)
                : null,
            textAlign: TextAlign.start,
          ),
        ),
      ],
    );
  }
}
