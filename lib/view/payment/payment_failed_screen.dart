import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/view/payment/widgets/payment_failure_text.dart';

class PaymentFailedScreen extends StatelessWidget {
  const PaymentFailedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final message = paymentFailureText(context, Get.find<PaymentController>().failure.value);
    return ZlResultScreen(
      tone: ZlResultTone.failure,
      title: context.strings.paymentFailedTitle,
      body: message == null || message.isEmpty ? context.strings.paymentFailedBody : message,
      primaryLabel: context.strings.commonTryAgain,
      onPrimary: () => context.pop(),
    );
  }
}
