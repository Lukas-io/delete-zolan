import 'package:flutter/material.dart';
import 'package:zolan/design/widgets/zl_pull_refresh.dart';

class ZlCenteredScroll extends StatelessWidget {
  const ZlCenteredScroll({super.key, required this.child, this.padding = EdgeInsets.zero, this.onRefresh});

  final Widget child;
  final EdgeInsets padding;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scroll = CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: padding,
            child: Center(child: child),
          ),
        ),
      ],
    );
    final refresh = onRefresh;
    return refresh == null ? scroll : ZlPullRefresh(onRefresh: refresh, child: scroll);
  }
}
