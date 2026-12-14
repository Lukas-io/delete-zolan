import 'package:flutter/material.dart';
import 'package:zolan/core/services/keyboard/zl_keyboard.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_insets.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_bar_motion.dart';
import 'package:zolan/design/widgets/bar/zl_bar_scope.dart';
import 'package:zolan/design/widgets/bar/zl_frosted_surface.dart';
import 'package:zolan/design/widgets/bar/zl_keyboard_avoider.dart';
import 'package:zolan/design/widgets/bar/zl_under_bar_region.dart';

class ZlScaffold extends StatefulWidget {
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
  State<ZlScaffold> createState() => _ZlScaffoldState();
}

class _ZlScaffoldState extends State<ZlScaffold> {
  final ValueNotifier<double> _bottomReveal = ValueNotifier(0);

  @override
  void dispose() {
    _bottomReveal.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification notification) {
    _track(notification.depth, notification.metrics);
    return false;
  }

  bool _onMetrics(ScrollMetricsNotification notification) {
    _track(notification.depth, notification.metrics);
    return false;
  }

  void _track(int depth, ScrollMetrics metrics) {
    if (widget.bottom == null || depth != 0 || metrics.axis != Axis.vertical) return;
    final reveal = ZlBarMotion.revealFor(metrics.extentAfter);
    zlRunOutsideFrame(() {
      if (mounted) _bottomReveal.value = reveal;
    });
  }

  double _actionTop(BuildContext context) {
    final progress = ZlKeyboard.progressOf(context);
    return ZlSpace.s4 + (ZlSpace.s2 - ZlSpace.s4) * progress;
  }

  Widget _bottomBar(BuildContext context, Widget bottom, Color color, double barInset) {
    return ZlFrostedSurface(
      tint: color,
      reveal: _bottomReveal,
      hairline: ZlHairlineSide.none,
      padding: EdgeInsets.fromLTRB(
        ZlSpace.s4,
        _actionTop(context),
        ZlSpace.s4,
        barInset > 0 ? ZlSpace.s4 : ZlInsets.actionBottom(context),
      ),
      child: bottom,
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.backgroundColor ?? context.colors.surface0;
    final statusTop = MediaQuery.paddingOf(context).top;
    final barInset = ZlBottomBarScope.insetOf(context);
    final bar = widget.appBar;
    final bottom = widget.bottom;
    final topInset = bar == null ? (widget.padsTop ? statusTop : 0.0) : statusTop + bar.preferredSize.height;
    final content = Column(
      children: [
        SizedBox(height: topInset),
        Expanded(
          child: NotificationListener<ScrollMetricsNotification>(
            onNotification: _onMetrics,
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: ZlUnderBarRegion(
                top: bar == null ? 0 : topInset,
                bottom: bottom == null ? barInset : MediaQuery.sizeOf(context).height,
                child: widget.body,
              ),
            ),
          ),
        ),
        if (bottom != null) _bottomBar(context, bottom, color, barInset),
        SizedBox(height: barInset),
      ],
    );
    final page = Stack(
      fit: StackFit.expand,
      children: [
        barInset > 0 ? MediaQuery.removePadding(context: context, removeBottom: true, child: content) : content,
        if (bar != null) Positioned(top: statusTop, left: 0, right: 0, height: bar.preferredSize.height, child: bar),
      ],
    );
    return ZlBarScope(
      hasBar: bar != null,
      child: Scaffold(
        backgroundColor: color,
        resizeToAvoidBottomInset: false,
        body: widget.resizeToAvoidBottomInset ? ZlKeyboardAvoider(child: page) : page,
      ),
    );
  }
}
