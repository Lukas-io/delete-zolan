import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

enum ZlBadgeTone { success, pending, failed, neutral, brand }

class ZlBadge extends StatelessWidget {
  const ZlBadge({super.key, required this.label, this.tone = ZlBadgeTone.success});

  const ZlBadge.success({super.key, this.label = Copy.statusSuccess}) : tone = ZlBadgeTone.success;

  const ZlBadge.pending({super.key, this.label = Copy.statusPending}) : tone = ZlBadgeTone.pending;

  const ZlBadge.failed({super.key, this.label = Copy.statusFailed}) : tone = ZlBadgeTone.failed;

  final String label;
  final ZlBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (background, foreground) = switch (tone) {
      ZlBadgeTone.success => (c.successSoft, c.success),
      ZlBadgeTone.pending => (c.warningSoft, c.warning),
      ZlBadgeTone.failed => (c.dangerSoft, c.danger),
      ZlBadgeTone.neutral => (c.fill, c.inkMuted),
      ZlBadgeTone.brand => (c.brandSoft, c.brand),
    };
    return Container(
      height: ZlSize.badgeHeight,
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s3),
      alignment: Alignment.center,
      decoration: ShapeDecoration(color: background, shape: const StadiumBorder()),
      child: Text(label, maxLines: 1, style: context.type.smallMedium.copyWith(color: foreground)),
    );
  }
}
