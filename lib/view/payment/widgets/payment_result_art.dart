import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/design/widgets/zl_result_screen.dart';

class PaymentResultArt extends StatelessWidget {
  const PaymentResultArt({super.key});

  static const String _personalAsset = 'assets/images/payment/transfer_success.png';
  static const String _businessAsset = 'assets/images/payment/transfer_success_business.png';

  @override
  Widget build(BuildContext context) {
    final asset = Get.find<SessionController>().isBusiness ? _businessAsset : _personalAsset;
    return Image.asset(asset, width: ZlResultScreen.artSize, height: ZlResultScreen.artSize);
  }
}
