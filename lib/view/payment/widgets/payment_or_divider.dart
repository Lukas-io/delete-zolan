import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_divider.dart';

class PaymentOrDivider extends StatelessWidget {
  const PaymentOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: ZlDivider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
          child: Text(context.strings.paymentOr, style: context.type.bodyLgMedium),
        ),
        const Expanded(child: ZlDivider()),
      ],
    );
  }
}
