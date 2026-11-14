import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_link_text.dart';

class AuthResendLine extends StatelessWidget {
  const AuthResendLine({
    super.key,
    required this.prompt,
    required this.action,
    required this.onResend,
    this.countdown,
    this.textAlign = TextAlign.start,
  });

  final String prompt;
  final String action;
  final VoidCallback onResend;
  final String? countdown;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final isCounting = countdown != null;
    return ZlMorph(
      child: ZlSwap(
        value: isCounting,
        child: SizedBox(
          width: double.infinity,
          child: isCounting
              ? Text(countdown!, textAlign: textAlign, style: context.type.body.copyWith(color: context.colors.inkMuted))
              : ZlLinkText(text: prompt, link: action, onTap: onResend, textAlign: textAlign),
        ),
      ),
    );
  }
}
