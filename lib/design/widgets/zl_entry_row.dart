import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlEntryRow extends StatelessWidget {
  const ZlEntryRow({
    super.key,
    required this.avatar,
    required this.title,
    required this.subtitle,
    required this.semanticsLabel,
    this.trailing,
    this.onTap,
    this.showsDivider = true,
  });

  final Widget avatar;
  final String title;
  final String subtitle;
  final String semanticsLabel;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showsDivider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ZlSize.row),
      child: Row(
        children: [
          avatar,
          const SizedBox(width: ZlSpace.s3),
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: showsDivider ? Border(bottom: BorderSide(color: c.line)) : null,
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: ZlSpace.s3, bottom: ZlSpace.s3 - ZlSize.hairline),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium),
                          const SizedBox(height: ZlSpace.s1),
                          Text(subtitle, style: context.type.body.copyWith(color: c.inkMuted)),
                        ],
                      ),
                    ),
                    if (trailing != null) ...[const SizedBox(width: ZlSpace.s3), trailing!],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      excludeSemantics: onTap != null,
      label: semanticsLabel,
      child: onTap == null ? row : ZlPressable.row(onTap: onTap, child: row),
    );
  }
}
