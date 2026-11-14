import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlScaffold extends StatelessWidget {
  const ZlScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.bottom,
    this.backgroundColor,
    this.resizeToAvoidBottomInset = true,
    this.padsTop = true,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? bottom;
  final Color? backgroundColor;
  final bool resizeToAvoidBottomInset;
  final bool padsTop;

  @override
  Widget build(BuildContext context) {
    final color = backgroundColor ?? context.colors.surface0;
    return Scaffold(
      backgroundColor: color,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      body: Column(
        children: [
          if (appBar != null)
            Padding(
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top),
              child: SizedBox(height: appBar!.preferredSize.height, child: appBar),
            )
          else if (padsTop)
            SizedBox(height: MediaQuery.paddingOf(context).top),
          Expanded(child: body),
          if (bottom != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: bottom,
              ),
            ),
        ],
      ),
    );
  }
}
