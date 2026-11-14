import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/model/auth/signup_password_rule.dart';

class SignupPasswordRules extends StatelessWidget {
  const SignupPasswordRules({super.key, required this.metRules});

  final Set<SignupPasswordRule> metRules;

  static const double _rowGap = 12;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < SignupPasswordRule.values.length; i++) ...[
          if (i > 0) const SizedBox(height: _rowGap),
          _RuleRow(label: SignupPasswordRule.values[i].label, isMet: metRules.contains(SignupPasswordRule.values[i])),
        ],
      ],
    );
  }
}

class _RuleRow extends StatelessWidget {
  const _RuleRow({required this.label, required this.isMet});

  final String label;
  final bool isMet;

  static const double _size = 16;
  static const double _checkSize = 12;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      checked: isMet,
      child: Row(
        children: [
          AnimatedContainer(
            duration: ZlMotion.of(context, ZlMotion.quick),
            curve: ZlMotion.fadeCurve,
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              color: isMet ? c.successSoft : c.surface1,
              shape: BoxShape.circle,
              border: Border.all(color: isMet ? c.success : c.line),
            ),
            alignment: Alignment.center,
            child: isMet ? ZlIcon(ZlIcons.check, size: _checkSize, color: c.success) : null,
          ),
          const SizedBox(width: ZlSpace.s2),
          Expanded(child: Text(label, style: context.type.small.copyWith(color: c.inkMuted))),
        ],
      ),
    );
  }
}
