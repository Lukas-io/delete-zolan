import 'package:flutter/material.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class WalletSheetPage<T> extends Page<T> {
  const WalletSheetPage({super.key, required this.child, super.name});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) {
    return ModalBottomSheetRoute<T>(
      settings: this,
      builder: (_) => child,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      modalBarrierColor: context.colors.scrim,
      capturedThemes: InheritedTheme.capture(from: context, to: Navigator.of(context, rootNavigator: true).context),
      sheetAnimationStyle: ZlMotion.sheet(context),
    );
  }
}
