import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_balanced_text.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_centered_scroll.dart';

class ZlStateCard extends StatelessWidget {
  const ZlStateCard({
    super.key,
    this.title,
    this.body,
    this.icon = ZlIcons.warning,
    this.actionLabel,
    this.onAction,
    this.onRefresh,
  });

  final String? title;
  final String? body;
  final ZlIcons icon;
  final String? actionLabel;
  final ZlTapCallback? onAction;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final card = Padding(
      padding: const EdgeInsets.all(ZlSpace.s6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: c.fill, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: ZlIcon(icon, size: 24, color: c.ink),
          ),
          const SizedBox(height: ZlSpace.s4),
          ZlBalancedText(title ?? context.strings.commonSomethingWentWrong, style: context.type.h6),
          if (body != null) ...[
            const SizedBox(height: 4),
            ZlBalancedText(body!, style: context.type.body.copyWith(color: c.inkMuted)),
          ],
          if (onAction != null) ...[
            const SizedBox(height: ZlSpace.s5),
            ZlButton(
              label: actionLabel ?? context.strings.commonTryAgain,
              onPressed: onAction,
              isBlock: false,
              variant: ZlButtonVariant.secondary,
            ),
          ],
        ],
      ),
    );
    final refresh = onRefresh;
    return refresh == null ? Center(child: card) : ZlCenteredScroll(onRefresh: refresh, child: card);
  }
}
