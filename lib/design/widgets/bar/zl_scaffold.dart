import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_insets.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_bar_scope.dart';
import 'package:zolan/design/widgets/bar/zl_under_bar_region.dart';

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
    final statusTop = MediaQuery.paddingOf(context).top;
    final barInset = ZlBottomBarScope.insetOf(context);
    final bar = appBar;
    final topInset = bar == null ? (padsTop ? statusTop : 0.0) : statusTop + bar.preferredSize.height;
    final content = Column(
      children: [
        SizedBox(height: topInset),
        Expanded(
          child: ZlUnderBarRegion(
            top: bar == null ? 0 : topInset,
            bottom: bottom == null ? barInset : 0,
            child: body,
          ),
        ),
        if (bottom != null)
          Padding(
            padding: EdgeInsets.fromLTRB(
              ZlSpace.s4,
              ZlSpace.s4,
              ZlSpace.s4,
              barInset > 0 ? ZlSpace.s4 : ZlInsets.actionBottom(context),
            ),
            child: bottom,
          ),
        SizedBox(height: barInset),
      ],
    );
    return ZlBarScope(
      hasBar: bar != null,
      child: Scaffold(
        backgroundColor: color,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        body: Stack(
          fit: StackFit.expand,
          children: [
            barInset > 0 ? MediaQuery.removePadding(context: context, removeBottom: true, child: content) : content,
            if (bar != null)
              Positioned(
                top: statusTop,
                left: 0,
                right: 0,
                height: bar.preferredSize.height,
                child: bar,
              ),
          ],
        ),
      ),
    );
  }
}
