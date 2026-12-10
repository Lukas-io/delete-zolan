import 'package:flutter/material.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/auth/widgets/auth_verifying_line.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/forgot_controller.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/view/auth/widgets/auth_resend_line.dart';
import 'package:zolan/view/auth/widgets/auth_scaffold.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class ForgotOtpScreen extends StatefulWidget {
  const ForgotOtpScreen({super.key});

  @override
  State<ForgotOtpScreen> createState() => _ForgotOtpScreenState();
}

class _ForgotOtpScreenState extends State<ForgotOtpScreen> {
  final ForgotController _controller = Get.find<ForgotController>();
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify(String code) async {
    final isValid = await _controller.verifyCode(code);
    if (!mounted) return;
    if (isValid) {
      await context.push(AuthRoutes.forgotNewPassword);
      if (mounted) _code.clear();
      return;
    }
    await Future<void>.delayed(ZlMotion.morph);
    if (mounted) _code.clear();
  }

  Future<void> _resend() async {
    final result = await _controller.resendCode();
    if (result == null) return;
    result.sent ? ZlToast.success(ZlL10n.strings.authForgotResendSent) : ZlToast.error(result.failureMessage!);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: context.strings.authForgotOtpTitle,
      subtitle: Obx(() => Text(context.strings.authForgotOtpSubtitle(_controller.trimmedEmail))),
      children: [
        Obx(
          () => ZlOtpInput(
            length: _controller.otpLength.value!,
            controller: _code,
            error: forgotFieldText(context.strings, _controller.otpError.value),
            onChanged: _controller.codeChanged,
            onCompleted: _verify,
          ),
        ),
        const SizedBox(height: ZlSpace.s6),
        Obx(
          () => AuthResendLine(
            prompt: context.strings.authForgotResendPrompt,
            action: context.strings.authForgotResendAction,
            onResend: _resend,
            countdownLabel: context.strings.authForgotResendCountdown,
            until: _controller.resend.until.value,
          ),
        ),
        Obx(() => AuthVerifyingLine(isVisible: _controller.verifyState.value == LoadState.loading)),
      ],
    );
  }
}
