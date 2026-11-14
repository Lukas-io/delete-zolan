import 'package:flutter/material.dart';
import 'package:zolan/design/widgets/zl_check.dart';
import 'package:zolan/model/auth/signup_password_rule.dart';

class SignupPasswordRules extends StatelessWidget {
  const SignupPasswordRules({super.key, required this.metRules});

  final Set<SignupPasswordRule> metRules;

  static const double _rowGap = 10;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < SignupPasswordRule.values.length; i++) ...[
          if (i > 0) const SizedBox(height: _rowGap),
          ZlCheckRow(label: SignupPasswordRule.values[i].label, isMet: metRules.contains(SignupPasswordRule.values[i])),
        ],
      ],
    );
  }
}
