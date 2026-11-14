import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/payment/payment_controller.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/router/payment_routes.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_keypad.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_result.dart';

class PaymentPinScreen extends StatefulWidget {
  const PaymentPinScreen({super.key, required this.channel});

  final PaymentChannel channel;

  @override
  State<PaymentPinScreen> createState() => _PaymentPinScreenState();
}

class _PaymentPinScreenState extends State<PaymentPinScreen> {
  static const int _length = 4;

  final PaymentController _payment = Get.find<PaymentController>();
  String _pin = '';

  void _digit(String digit) {
    if (_payment.isSubmitting.value || _pin.length >= _length) return;
    setState(() => _pin += digit);
    if (_pin.length == _length) _submit();
  }

  void _delete() {
    if (_payment.isSubmitting.value || _pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  Future<void> _submit() async {
    final result = await _payment.submit(_pin);
    if (!mounted) return;
    final code = widget.channel.code;
    if (result.status == PaymentStatus.approved) {
      ZlHaptics.sent();
      context.go(PaymentRoutes.successOf(code));
      return;
    }
    await context.push(PaymentRoutes.failedOf(code));
    if (mounted) setState(() => _pin = '');
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: const ZlAppBar(),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(PaymentCopy.pinTitle, style: context.type.h4),
                  ).zlEnter(context),
                  const SizedBox(height: ZlSpace.group),
                  Semantics(
                    container: true,
                    value: '${_pin.length}/$_length',
                    child: Row(
                      children: [
                        for (var i = 0; i < _length; i++) ...[
                          if (i > 0) const SizedBox(width: ZlSpace.s2h),
                          ZlOtpBox(isFilledMark: i < _pin.length),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.only(
              top: ZlSpace.s4,
              bottom: MediaQuery.paddingOf(context).bottom + ZlSpace.s4,
            ),
            child: ZlKeypad(onDigit: _digit, onDelete: _delete),
          ),
        ],
      ),
    );
  }
}
