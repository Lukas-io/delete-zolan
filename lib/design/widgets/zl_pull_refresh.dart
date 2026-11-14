import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlPullRefresh extends StatelessWidget {
  const ZlPullRefresh({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: context.colors.brand,
      backgroundColor: context.colors.surface1,
      onRefresh: () {
        ZlHaptics.thresholdCrossed();
        return onRefresh();
      },
      child: child,
    );
  }
}
