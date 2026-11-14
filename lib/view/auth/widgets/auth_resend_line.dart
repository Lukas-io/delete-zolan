import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_clock.dart';
import 'package:zolan/design/widgets/zl_link_text.dart';

class AuthResendLine extends StatelessWidget {
  const AuthResendLine({
    super.key,
    required this.prompt,
    required this.action,
    required this.onResend,
    required this.countdownLabel,
    this.until,
    this.textAlign = TextAlign.start,
  });

  final String prompt;
  final String action;
  final VoidCallback onResend;
  final String Function(int seconds) countdownLabel;
  final DateTime? until;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final target = until;
    if (target == null) return _line(context, null);
    return ZlClock(
      until: target,
      builder: (context, left) => _line(context, left > Duration.zero ? ZlClock.wholeSeconds(left) : null),
    );
  }

  Widget _line(BuildContext context, int? seconds) {
    final isCounting = seconds != null;
    return ZlMorph(
      child: ZlSwap(
        value: isCounting,
        child: SizedBox(
          width: double.infinity,
          child: isCounting
              ? Text(
                  countdownLabel(seconds),
                  textAlign: textAlign,
                  style: context.type.body.copyWith(color: context.colors.inkMuted),
                )
              : ZlLinkText(text: prompt, link: action, onTap: onResend, textAlign: textAlign),
        ),
      ),
    );
  }
}
