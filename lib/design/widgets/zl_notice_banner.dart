import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

enum ZlNoticeTone { info, success, warning, danger }

class ZlNoticeBanner extends StatelessWidget {
  const ZlNoticeBanner({super.key, required this.message, this.tone = ZlNoticeTone.info, this.icon});

  final String message;
  final ZlNoticeTone tone;
  final ZlIcons? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground, glyph) = switch (tone) {
      ZlNoticeTone.info => (c.brandSoft, c.brand, ZlIcons.info),
      ZlNoticeTone.success => (c.successSoft, c.success, ZlIcons.checkCircle),
      ZlNoticeTone.warning => (c.warningSoft, c.warning, ZlIcons.warning),
      ZlNoticeTone.danger => (c.dangerSoft, c.danger, ZlIcons.warning),
    };
    return Container(
      padding: const EdgeInsets.all(ZlSpace.s3),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(ZlRadius.md)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZlIcon(icon ?? glyph, size: ZlSize.iconField, color: foreground),
          const SizedBox(width: ZlSpace.s2),
          Expanded(
            child: Text(message, style: context.type.bodyMedium.copyWith(color: foreground)),
          ),
        ],
      ),
    );
  }
}
