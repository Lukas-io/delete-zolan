import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class AccountMenuRow extends StatelessWidget {
  const AccountMenuRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.showsDivider = true,
    this.isDestructive = false,
    this.hasDestructiveTitle = false,
    this.showsChevron = true,
  });

  final ZlIcons icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool showsDivider;
  final bool isDestructive;
  final bool hasDestructiveTitle;
  final bool showsChevron;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = Row(
      children: [
        Container(
          width: ZlSize.leading,
          height: ZlSize.leading,
          decoration: BoxDecoration(color: isDestructive ? c.dangerSoft : c.fill, shape: BoxShape.circle),
          alignment: Alignment.center,
          child: ZlIcon(icon, size: ZlSize.iconField, color: isDestructive ? c.danger : c.ink),
        ),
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
      button: true,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ZlSize.row),
          child: row,
        ),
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

class AccountDetailRow extends StatelessWidget {
  const AccountDetailRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.type.bodyMedium.copyWith(color: c.inkSubtle)),
          const SizedBox(width: ZlSpace.s4),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: context.type.bodyMedium.copyWith(color: c.ink),
            ),
          ),
        ],
      ),
    );
  }
}
