import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/view/payment/widgets/payment_result_art.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key, required this.channel});

  final PaymentChannel channel;

  @override
  Widget build(BuildContext context) {
    final record = Get.find<PaymentController>().record.value;
    final isSettled = record?.status == TransactionStatus.success;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(PaymentRoutes.payment);
      },
      child: ZlResultScreen(
        art: const PaymentResultArt(),
        title: isSettled
            ? PaymentCopy.successTitle
            : PaymentCopy.submittedTitle,
        body: isSettled
            ? PaymentCopy.successBody
            : PaymentCopy.submittedBody(channel),
        primaryLabel: PaymentCopy.done,
        onPrimary: () => context.go(PaymentRoutes.payment),
        secondaryLabel: record == null ? null : PaymentCopy.shareReceipt,
        onSecondary: record == null
            ? null
            : () => context.push(HomeRoutes.transactionDetailOf(record.id)),
      ),
    ).shielded('payment_success');
  }
}
