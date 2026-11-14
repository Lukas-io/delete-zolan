import 'package:flutter/material.dart';
import 'package:zolan/core/copy/shell_copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_scaffold.dart';
import 'package:zolan/design/widgets/zl_app_bar.dart';

class ZlPlaceholderScreen extends StatelessWidget {
  const ZlPlaceholderScreen({super.key, required this.title, this.isTab = false});

  final String title;
  final bool isTab;

  @override
  Widget build(BuildContext context) {
    return ZlScaffold(
      appBar: ZlAppBar(title: title, showsBack: !isTab),
      body: Center(
        child: Text(ShellCopy.placeholderBody, style: context.type.body.copyWith(color: context.colors.inkSubtle)),
      ),
    );
  }
}
