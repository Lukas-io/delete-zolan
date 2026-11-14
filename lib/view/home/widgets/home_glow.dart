import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_glow.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/bar/zl_bar_scope.dart';

class HomeGlow extends StatelessWidget {
  const HomeGlow({super.key});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.highContrastOf(context)) return const SizedBox.shrink();
    final barBottom = MediaQuery.paddingOf(context).top + ZlSize.topBar;
    final bar = ZlBarScope.maybeOf(context);
    final glow = IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: ZlGlow.brand(context)),
        child: SizedBox(height: barBottom + ZlGlow.fadeBelowBar, width: double.infinity),
      ),
    );
    return Positioned(
      top: -barBottom,
      left: 0,
      right: 0,
      child: bar == null
          ? glow
          : ValueListenableBuilder<double>(
              valueListenable: bar.pixels,
              child: glow,
              builder: (context, pixels, child) => Transform.translate(offset: Offset(0, -pixels), child: child),
            ),
    );
  }
}
