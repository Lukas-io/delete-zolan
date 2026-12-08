import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/auth/signup/signup_step_layout.dart';
import 'package:zolan/view/auth/widgets/auth_resend_line.dart';
import 'package:zolan/view/auth/widgets/signup_shake.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/controller/auth/signup_otp_flow.dart';

class SignupOtpStep extends StatefulWidget {
  const SignupOtpStep({super.key});

  @override
  State<SignupOtpStep> createState() => _SignupOtpStepState();
}

class _SignupOtpStepState extends State<SignupOtpStep> {
  final SignupController _controller = Get.find<SignupController>();
  final TextEditingController _code = TextEditingController();

  SignupOtpFlow get _otp => _controller.otp;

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
    final isSent = await _otp.request();
    if (!mounted || isSent) return;
    ZlToast.error(_otp.failure?.message ?? AuthSignupCopy.genericError);
  }

  Future<void> _resend() async {
    _otp.clearError();
    _code.clear();
    final isSent = await _otp.requestAgain();
    if (!mounted) return;
    if (isSent) {
      ZlToast.success(AuthSignupCopy.resendSent);
      return;
    }
    if (!_otp.resend.isActive) {
      ZlToast.error(_otp.failure?.message ?? AuthSignupCopy.genericError);
    }
  }

  Future<void> _verify(String code) async {
    if (_otp.verifyState.value == LoadState.loading) return;
    final isValid = await _otp.verify(code);
    if (!mounted) return;
    if (isValid) {
      _controller.goNext();
      return;
    }
    ZlToast.error(_otp.failure?.message ?? AuthSignupCopy.invalidCode);
    await Future<void>.delayed(ZlMotion.morph);
    if (mounted) _code.clear();
  }

  @override
  Widget build(BuildContext context) {
    return SignupStepLayout(
      title: AuthSignupCopy.otpTitle,
      subtitle: AuthSignupCopy.otpSubtitle(_controller.trimmedEmail),
      children: [
        Obx(() {
          final length = _otp.length.value;
          if (length == null) return const SizedBox.shrink();
          return SignupShake(
            signal: _otp.failures.value,
            child: ZlOtpInput(
              length: length,
              controller: _code,
              error: signupFieldText(_otp.error.value),
              onChanged: (_) => _otp.clearError(),
              onCompleted: _verify,
            ),
          );
        }),
        Obx(
          () => AuthResendLine(
            prompt: AuthSignupCopy.resendPrompt,
            action: AuthSignupCopy.resendAction,
            onResend: _resend,
            countdownLabel: AuthSignupCopy.resendCountdown,
            until: _otp.resend.until.value,
            textAlign: TextAlign.start,
          ),
        ),
      ],
    );
  }
}
