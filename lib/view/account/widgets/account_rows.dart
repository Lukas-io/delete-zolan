import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/view/account/widgets/account_svg_icon.dart';

class AccountMenuRow extends StatelessWidget {
  const AccountMenuRow({
    super.key,
    this.icon,
    this.asset,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.showsDivider = true,
    this.isDestructive = false,
    this.hasDestructiveTitle = false,
    this.showsChevron = true,
    this.badge,
  }) : assert(icon != null || asset != null);

  final ZlIcons? icon;
  final AccountAsset? asset;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final bool showsDivider;
  final bool isDestructive;
  final bool hasDestructiveTitle;
  final bool showsChevron;
  final Widget? badge;

  Widget _leading(Color color) {
    final asset = this.asset;
    if (asset != null) return AccountSvgIcon(asset, size: ZlSize.iconBar, color: color);
    return ZlIcon(icon!, size: ZlSize.iconBar, color: color);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = Row(
      children: [
        _leading(isDestructive ? c.danger : c.brand),
        const SizedBox(width: ZlSpace.s3),
        Expanded(
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: context.type.bodyMedium.copyWith(color: hasDestructiveTitle ? c.danger : c.ink),
                        ),
                        Text(subtitle, style: context.type.body.copyWith(color: c.inkSubtle)),
                      ],
                    ),
                  ),
                  if (badge != null) ...[const SizedBox(width: ZlSpace.s3), badge!],
                  if (showsChevron) ...[
                    const SizedBox(width: ZlSpace.s3),
                    ZlIcon(ZlIcons.chevronRight, color: c.inkPlaceholder),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
    return Semantics(
      button: onTap != null,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: ZlSize.row),
        child: onTap == null ? row : ZlPressable.row(onTap: onTap, child: row),
      ),
    );
  }
}

class AccountSimpleRow extends StatelessWidget {
  const AccountSimpleRow({
    super.key,
    required this.title,
    this.leading,
    this.trailing,
    this.onTap,
    this.showsChevron = false,
    this.height = defaultHeight,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showsChevron;

  static const double defaultHeight = 56;

  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final end = trailing ?? (showsChevron ? ZlIcon(ZlIcons.chevronRight, color: c.inkPlaceholder) : null);
    final row = SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: ZlSpace.gutter),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: ZlSpace.s3)],
            Expanded(
              child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium),
            ),
            if (end != null) ...[const SizedBox(width: ZlSpace.s3), end],
          ],
        ),
      ),
    );
    return Semantics(
      button: onTap != null,
      label: title,
      excludeSemantics: onTap != null,
      child: onTap == null ? row : ZlPressable.row(onTap: onTap, child: row),
    );
  }
}
