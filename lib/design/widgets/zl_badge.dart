import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

enum ZlBadgeTone { success, pending, failed, neutral, brand }

class ZlBadge extends StatelessWidget {
  const ZlBadge({super.key, required String this.label, this.tone = ZlBadgeTone.success});

  const ZlBadge.success({super.key, this.label}) : tone = ZlBadgeTone.success;

  const ZlBadge.pending({super.key, this.label}) : tone = ZlBadgeTone.pending;

  const ZlBadge.failed({super.key, this.label}) : tone = ZlBadgeTone.failed;

  final String? label;
  final ZlBadgeTone tone;

  String _defaultLabel(BuildContext context) => switch (tone) {
    ZlBadgeTone.success => context.strings.commonStatusSuccess,
    ZlBadgeTone.pending => context.strings.commonStatusPending,
    ZlBadgeTone.failed => context.strings.commonStatusFailed,
    ZlBadgeTone.neutral || ZlBadgeTone.brand => '',
  };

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
      child: Text(
        label ?? _defaultLabel(context),
        maxLines: 1,
        style: context.type.smallMedium.copyWith(color: foreground),
      ),
    );
  }
}
