import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_content_spinner.dart';

class ZlLoader extends StatelessWidget {
  const ZlLoader({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.surface0,
    child: const ZlContentSpinner(),
  );
}
