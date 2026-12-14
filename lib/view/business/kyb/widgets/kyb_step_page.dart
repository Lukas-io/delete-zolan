import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

class KybStepPage extends StatelessWidget {
  const KybStepPage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(ZlSpace.gutter, ZlSpace.s2, ZlSpace.gutter, ZlSpace.s6),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: context.type.h5).zlEnter(context),
            const SizedBox(height: ZlSpace.s6),
            for (var i = 0; i < children.length; i++) ...[
              children[i].zlEnter(context, index: i + 1),
              if (i < children.length - 1) const SizedBox(height: ZlSpace.s4),
            ],
          ],
        ),
      ),
    );
  }
}
