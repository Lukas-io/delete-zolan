import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(title, textAlign: TextAlign.center, style: context.type.h5),
        ).zlEnter(context),
        const SizedBox(height: ZlSpace.s1),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: context.colors.inkSubtle),
        ).zlEnter(context, index: 1),
      ],
    );
  }
}
