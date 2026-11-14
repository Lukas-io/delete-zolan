import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_button.dart';

class ZlStateCard extends StatelessWidget {
  const ZlStateCard({
    super.key,
    this.title = Copy.somethingWentWrong,
    this.body,
    this.icon = ZlIcons.warning,
    this.actionLabel = Copy.tryAgain,
    this.onAction,
  });

  final String title;
  final String? body;
  final ZlIcons icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Center(
      child: Padding(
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
            Text(title, textAlign: TextAlign.center, style: context.type.h6),
            if (body != null) ...[
              const SizedBox(height: 4),
              Text(body!, textAlign: TextAlign.center, style: context.type.body.copyWith(color: c.inkMuted)),
            ],
            if (onAction != null && actionLabel != null) ...[
              const SizedBox(height: ZlSpace.s5),
              ZlButton(label: actionLabel!, onPressed: onAction, isBlock: false, variant: ZlButtonVariant.secondary),
            ],
          ],
        ),
      ),
    );
  }
}
