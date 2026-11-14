import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';
import 'package:zolan/design/widgets/zl_progress_bar.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/core/router/zl_nav.dart';

class SignupScaffold extends StatelessWidget {
  const SignupScaffold({
    super.key,
    required this.step,
    required this.title,
    required this.children,
    this.subtitle,
    this.bottom,
    this.gap = ZlSpace.s6,
  });

  final SignupStep step;
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget? bottom;
  final double gap;

  static void goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    ZlNav.go(context, AuthRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(
        onBack: () => goBack(context),
        bottom: step == SignupStep.nationality || step == SignupStep.email ? null : ZlProgressBar(value: step.progress),
      ),
      bottom: bottom,
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(header: true, child: Text(title, style: context.type.h4)).zlEnter(context),
              if (subtitle != null) ...[
                const SizedBox(height: ZlSpace.s1),
                Text(subtitle!, style: context.type.body.copyWith(color: context.colors.inkMuted)).zlEnter(context, index: 1),
              ],
              for (var i = 0; i < children.length; i++) ...[
                SizedBox(height: gap),
                children[i].zlEnter(context, index: i + 2),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
