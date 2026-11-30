import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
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

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, border, foreground) = switch (style) {
      ZlChipStyle.outlined => (Colors.transparent, c.line, c.ink),
      ZlChipStyle.selected => (c.brandSoft, c.brand, c.ink),
      ZlChipStyle.active => (c.brand, Colors.transparent, c.onBrand),
    };
    return ZlPressable(
      onTap: onTap,
      child: Container(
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
              child: Text(label, style: context.type.bodyMedium.copyWith(color: foreground)),
            ),
            if (trailing != null) ZlIcon(trailing!, size: ZlSize.iconField, color: c.inkSubtle),
          ],
        ),
      ),
    );
  }
}
