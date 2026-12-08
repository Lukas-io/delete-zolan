import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_option_labels.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/model/auth/password_policy.dart';

class SignupPasswordRules extends StatelessWidget {
  const SignupPasswordRules({super.key, required this.rules, required this.metRules, this.isList = false});

  final List<PasswordRule> rules;
  final Set<PasswordRule> metRules;
  final bool isList;

  @override
  Widget build(BuildContext context) {
    if (isList) {
      return Column(
        children: [
          for (final rule in rules)
            Padding(
              padding: const EdgeInsets.only(bottom: ZlSpace.s2h),
              child: ZlCheckRow(label: context.strings.passwordRuleSentence(rule), isMet: metRules.contains(rule)),
            ),
        ],
      );
    }
    return Wrap(
      spacing: ZlSpace.s2,
      runSpacing: ZlSpace.s2,
      children: [
        for (final rule in rules)
          _RuleChip(label: context.strings.passwordRuleLabel(rule), isMet: metRules.contains(rule)),
      ],
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label, required this.isMet});

  final String label;
  final bool isMet;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      checked: isMet,
      child: AnimatedContainer(
        duration: ZlMotion.of(context, ZlMotion.quick),
        curve: ZlMotion.fadeCurve,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3, vertical: ZlSpace.s1h),
        decoration: ShapeDecoration(color: c.fill, shape: const StadiumBorder()),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSize(
              duration: ZlMotion.of(context, ZlMotion.quick),
              curve: ZlMotion.fadeCurve,
              child: isMet
                  ? Padding(
                      padding: const EdgeInsets.only(right: ZlSpace.s1),
                      child: ZlIcon(ZlIcons.check, size: 14, color: c.success),
                    )
                  : const SizedBox.shrink(),
            ),
            Text(label, style: context.type.small.copyWith(color: c.inkMuted)),
          ],
        ),
      ),
    );
  }
}
