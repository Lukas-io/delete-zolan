import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_insets.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

class SignupStepLayout extends StatelessWidget {
  const SignupStepLayout({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.button,
    this.gap = ZlSpace.s6,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? button;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final action = button;
    return Column(
      children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(header: true, child: Text(title, style: context.type.h4)),
                  if (subtitle != null) ...[
                    const SizedBox(height: ZlSpace.s1),
                    Text(subtitle!, style: context.type.body.copyWith(color: context.colors.inkMuted)),
                  ],
                  for (final child in children) ...[SizedBox(height: gap), child],
                ],
              ),
            ),
          ),
        ),
        if (action != null)
          Padding(
            padding: EdgeInsets.fromLTRB(ZlSpace.s4, ZlSpace.s4, ZlSpace.s4, ZlInsets.actionBottom(context)),
            child: action,
          ),
      ],
    );
  }
}
