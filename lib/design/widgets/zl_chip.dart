import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

enum ZlChipStyle { outlined, selected, active }

class ZlChip extends StatelessWidget {
  const ZlChip({
    super.key,
    required this.label,
    this.style = ZlChipStyle.outlined,
    this.onTap,
    this.trailing,
    this.leading,
  });

  final String label;
  final ZlChipStyle style;
  final VoidCallback? onTap;
  final ZlIcons? trailing;
  final Widget? leading;

  void _tap() {
    ZlHaptics.selectionChanged();
    onTap!();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, border, foreground) = switch (style) {
      ZlChipStyle.outlined => (Colors.transparent, c.line, c.ink),
      ZlChipStyle.selected => (c.brandSoft, c.brand, c.ink),
      ZlChipStyle.active => (c.brand, Colors.transparent, c.onBrand),
    };
    return ZlPressable(
      onTap: onTap == null ? null : _tap,
      child: AnimatedContainer(
        duration: ZlMotion.of(context, ZlMotion.quick),
        curve: ZlMotion.fadeCurve,
        height: ZlSize.chip,
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
        decoration: ShapeDecoration(
          color: background,
          shape: StadiumBorder(side: BorderSide(color: border)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: ZlSpace.s1)],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s1),
              child: AnimatedDefaultTextStyle(
                duration: ZlMotion.of(context, ZlMotion.quick),
                style: context.type.bodyMedium.copyWith(color: foreground),
                child: Text(label),
              ),
            ),
            if (trailing != null) ZlIcon(trailing!, size: ZlSize.iconField, color: c.inkSubtle),
          ],
        ),
      ),
    );
  }
}
