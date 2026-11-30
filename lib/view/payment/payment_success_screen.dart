import 'package:flutter/material.dart';
import 'package:get/get.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/widgets/zl_capture_shield.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/view/payment/widgets/payment_result_art.dart';
import 'package:zolan/core/router/zl_nav.dart';

class PaymentSuccessScreen extends StatelessWidget {
  const PaymentSuccessScreen({super.key, required this.channel});

  final PaymentChannel channel;

  @override
  Widget build(BuildContext context) {
    final payment = Get.find<PaymentController>();
    final record = payment.record.value;
    final isProcessing = payment.isProcessing.value;
    final isSettled = record?.status == TransactionStatus.success;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) ZlNav.go(context, PaymentRoutes.payment);
      },
      child: ZlResultScreen(
        art: const PaymentResultArt(),
        title: isProcessing
            ? StepUpCopy.processingTitle
            : isSettled
            ? PaymentCopy.successTitle
            : PaymentCopy.submittedTitle,
        body: isProcessing
            ? StepUpCopy.processingBody
            : isSettled
            ? PaymentCopy.successBody
            : PaymentCopy.submittedBody(channel),
        primaryLabel: Copy.done,
        onPrimary: () => ZlNav.go(context, PaymentRoutes.payment),
        // TODO(off-design): hidden until the new design includes it
        // secondaryLabel: record == null ? null : PaymentCopy.shareReceipt,
        // onSecondary: record == null
        //     ? null
        //     : () => context.push(HomeRoutes.transactionDetailOf(record.id)),
      ),
    ).shielded('payment_success');
  }
}
