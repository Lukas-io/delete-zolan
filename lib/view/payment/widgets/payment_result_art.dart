import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

class PaymentResultArt extends StatelessWidget {
  const PaymentResultArt({super.key});

  static const String asset = 'assets/images/payment/transfer_success.png';
  static const double _scaleFrom = 0.6;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: context.reducesMotion ? 1 : _scaleFrom, end: 1),
      duration: ZlMotion.of(context, ZlMotion.elastic),
      curve: ZlMotion.springBouncy,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Image.asset(
        asset,
        width: ZlSize.resultArt,
        height: ZlSize.resultArt,
      ),
    );
  }
}
