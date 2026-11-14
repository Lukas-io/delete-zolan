import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_result.dart';

class PaymentPinScreen extends StatefulWidget {
  const PaymentPinScreen({super.key, required this.channel});

  final PaymentChannel channel;

  @override
  State<PaymentPinScreen> createState() => _PaymentPinScreenState();
}

class _PaymentPinScreenState extends State<PaymentPinScreen> {
  final PaymentController _payment = Get.find<PaymentController>();
  final GlobalKey<ZlPinScaffoldState> _pad = GlobalKey<ZlPinScaffoldState>();

  Future<void> _submit(String pin) async {
    final result = await _payment.submit(pin);
    if (!mounted) return;
    final code = widget.channel.code;
    if (result.status == PaymentStatus.approved) {
      ZlHaptics.sent();
      context.go(PaymentRoutes.successOf(code));
      return;
    }
    await context.push(PaymentRoutes.failedOf(code));
    _pad.currentState?.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ZlPinScaffold(
        key: _pad,
        title: PaymentCopy.pinTitle,
        isLoading: _payment.isSubmitting.value,
        onCompleted: _submit,
      ),
    );
  }
}
