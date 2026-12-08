import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/forgot_controller.dart';
import 'package:zolan/core/copy/auth_forgot_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/view/auth/widgets/auth_resend_line.dart';
import 'package:zolan/view/auth/widgets/auth_scaffold.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';

class ForgotOtpScreen extends StatefulWidget {
  const ForgotOtpScreen({super.key});

  @override
  State<ForgotOtpScreen> createState() => _ForgotOtpScreenState();
}

class _ForgotOtpScreenState extends State<ForgotOtpScreen> with SingleTickerProviderStateMixin {
  final ForgotController _controller = Get.find<ForgotController>();
  final TextEditingController _code = TextEditingController();
  late final AnimationController _shake = AnimationController(vsync: this, duration: ZlMotion.morph);

  @override
  void dispose() {
    _shake.dispose();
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
    ZlHaptics.error();
    if (!context.reducesMotion) _shake.forward(from: 0);
    await Future<void>.delayed(ZlMotion.morph);
    if (mounted) _code.clear();
  }

  Future<void> _resend() async {
    final result = await _controller.resendCode();
    if (result == null) return;
    result.sent ? ZlToast.success(AuthForgotCopy.resendSent) : ZlToast.error(result.failureMessage!);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: AuthForgotCopy.otpTitle,
      subtitle: Obx(() => Text(AuthForgotCopy.otpSubtitle(_controller.trimmedEmail))),
      children: [
        AnimatedBuilder(
          animation: _shake,
          builder: (context, child) {
            final wobble = math.sin(_shake.value * 4 * math.pi) * (1 - _shake.value) * 10;
            return Transform.translate(offset: Offset(wobble, 0), child: child);
          },
          child: Obx(
            () => ZlOtpInput(
              length: _controller.otpLength.value!,
              controller: _code,
              error: forgotFieldText(_controller.otpError.value),
              onChanged: _controller.codeChanged,
              onCompleted: _verify,
            ),
          ),
        ),
        const SizedBox(height: ZlSpace.s6),
        Obx(
          () => AuthResendLine(
            prompt: AuthForgotCopy.resendPrompt,
            action: AuthForgotCopy.resendAction,
            onResend: _resend,
            countdownLabel: AuthForgotCopy.resendCountdown,
            until: _controller.resend.until.value,
          ),
        ),
      ],
    );
  }
}
