import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';

class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.children,
    this.subtitle,
    this.bottom,
    this.onBack,
    this.showsBack = true,
    this.titleStyle,
  });

  final String title;
  final Widget? subtitle;
  final List<Widget> children;
  final Widget? bottom;
  final VoidCallback? onBack;
  final bool showsBack;
  final TextStyle? titleStyle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlScaffold(
      appBar: ZlAppBar(showsBack: showsBack, onBack: onBack),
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
              Semantics(header: true, child: Text(title, style: titleStyle ?? context.type.h4)).zlEnter(context),
              if (subtitle != null) ...[
                const SizedBox(height: ZlSpace.s1),
                DefaultTextStyle.merge(
                  style: context.type.body.copyWith(color: c.inkMuted),
                  child: subtitle!,
                ).zlEnter(context, index: 1),
              ],
              const SizedBox(height: ZlSpace.s6),
              for (var i = 0; i < children.length; i++) children[i].zlEnter(context, index: i + 2),
            ],
          ),
        ),
      ),
    );
  }
}
