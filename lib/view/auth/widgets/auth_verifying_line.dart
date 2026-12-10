import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_reveal.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

class AuthVerifyingLine extends StatelessWidget {
  const AuthVerifyingLine({super.key, required this.isVisible});

  final bool isVisible;

  static const double _size = 24;

  @override
  Widget build(BuildContext context) {
    return ZlReveal(
      isVisible: isVisible,
      child: Padding(
        padding: const EdgeInsets.only(top: ZlSpace.s4),
        child: Center(
          child: ZlSpinner(color: context.colors.brand, size: _size),
        ),
      ),
    );
  }
}
