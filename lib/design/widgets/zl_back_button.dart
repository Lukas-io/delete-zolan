import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlBackButton extends StatelessWidget {
  const ZlBackButton({super.key, required this.onPressed, this.isClose = false});

  final VoidCallback onPressed;
  final bool isClose;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isClose ? Copy.close : Copy.back,
      excludeSemantics: true,
      child: ZlPressable.text(
        onTap: onPressed,
        child: SizedBox.square(
          dimension: 44,
          child: Align(
            alignment: Alignment.centerLeft,
            child: ZlIcon(isClose ? ZlIcons.close : ZlIcons.platformBack, size: 24, color: context.colors.ink),
          ),
        ),
      ),
    );
  }
}
