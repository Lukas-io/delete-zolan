import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/motion/zl_reveal.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

class AuthVerifyingLine extends StatelessWidget {
  const AuthVerifyingLine({super.key, required this.isVisible});

  final bool isVisible;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlReveal(
      isVisible: isVisible,
      child: Padding(
        padding: const EdgeInsets.only(top: ZlSpace.s2),
        child: Row(
          children: [
            ZlSpinner(color: c.brand),
            const SizedBox(width: ZlSpace.s2),
            Text(context.strings.authVerifyingCode, style: context.type.small.copyWith(color: c.inkSubtle)),
          ],
        ),
      ),
    );
  }
}
