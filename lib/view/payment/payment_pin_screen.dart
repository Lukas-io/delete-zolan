import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';
import 'package:zolan/model/payment/payment_result.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/view/payment/widgets/payment_failure_text.dart';

class PaymentPinScreen extends StatefulWidget {
  const PaymentPinScreen({super.key});

  @override
  State<PaymentPinScreen> createState() => _PaymentPinScreenState();
}

class _PaymentPinScreenState extends State<PaymentPinScreen> {
  final PaymentController _payment = Get.find<PaymentController>();
  final GlobalKey<ZlPinScaffoldState> _pad = GlobalKey<ZlPinScaffoldState>();
  String? _error;
  int _errorSignal = 0;

  // TODO(api): Alipay and WeChat execute (POST /china-payments/execute) lists no PIN field, ask whether the PIN step stays for these channels (M7, draft 37)
  Future<void> _submit(String pin) async {
    setState(() => _error = null);
    final result = await _payment.submit(ZlStepUp.fromPin(pin));
    if (!mounted) return;
    final code = _payment.channel.code;
    switch (result.status) {
      case PaymentStatus.approved:
        ZlHaptics.sent();
        ZlNav.go(context, PaymentRoutes.successOf(code));
      case PaymentStatus.pending:
        ZlNav.go(context, PaymentRoutes.successOf(code));
      case PaymentStatus.wrongPin:
      case PaymentStatus.stepUpRequired:
        setState(() {
          _error = paymentFailureText(result);
          _errorSignal++;
        });
        _pad.currentState?.clear();
      case PaymentStatus.pinLocked:
      case PaymentStatus.rateLimited:
      case PaymentStatus.failed:
        await context.push(PaymentRoutes.failedOf(code));
        _pad.currentState?.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ZlPinScaffold(
        key: _pad,
        title: PaymentCopy.pinTitle,
        subtitle: _payment.isSubmitting.value ? StepUpCopy.processingSubtitle : null,
        error: _error,
        errorSignal: _errorSignal,
        isLoading: _payment.isSubmitting.value,
        onChanged: () {
          if (_error != null) setState(() => _error = null);
        },
        onCompleted: _submit,
      ),
    );
  }
}
