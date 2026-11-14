import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';

class PaymentPage extends StatelessWidget {
  const PaymentPage({
    super.key,
    required this.title,
    required this.children,
    this.bottom,
    this.onBack,
  });

  final String title;
  final List<Widget> children;
  final Widget? bottom;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(onBack: onBack),
      bottom: bottom,
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: context.type.h4),
            ).zlEnter(context),
            const SizedBox(height: ZlSpace.group),
            ...children,
          ],
        ),
      ),
    );
  }
}
