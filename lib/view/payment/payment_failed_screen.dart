import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/model/common/payment_channel.dart';

class PaymentFailedScreen extends StatelessWidget {
  const PaymentFailedScreen({super.key, required this.channel});

  final PaymentChannel channel;

  @override
  Widget build(BuildContext context) {
    final message = Get.find<PaymentController>().failureMessage.value;
    return ZlResultScreen(
      tone: ZlResultTone.failure,
      title: PaymentCopy.failedTitle,
      body: message == null || message.isEmpty
          ? PaymentCopy.failedBody
          : message,
      primaryLabel: PaymentCopy.tryAgain,
      onPrimary: () => context.pop(),
    );
  }
}
