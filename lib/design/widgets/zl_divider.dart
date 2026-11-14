import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

class ZlDivider extends StatelessWidget {
  const ZlDivider({super.key, this.indent = 0, this.endIndent = 0, this.color});

  final double indent;
  final double endIndent;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: ZlSize.hairline,
      indent: indent,
      endIndent: endIndent,
      color: color ?? context.colors.line,
    );
  }
}
