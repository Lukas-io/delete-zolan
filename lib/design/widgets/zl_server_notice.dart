import 'package:flutter/material.dart';
import 'package:zolan/core/copy/payment_safety_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/model/payment/payment_preview.dart';

class ZlServerNotice extends StatelessWidget {
  const ZlServerNotice({super.key, required this.title, required this.message, this.isBlocking = false});

  ZlServerNotice.fromServer(ServerNotice notice, {super.key})
    : title = PaymentSafetyCopy.noticeTitle(notice.kind),
      message = notice.message,
      isBlocking = notice.isBlocking;

  final String title;
  final String message;
  final bool isBlocking;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final background = isBlocking ? c.dangerSoft : c.warningSoft;
    final accent = isBlocking ? c.danger : c.warning;
    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(ZlSpace.s3),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(ZlRadius.md)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ZlIcon(ZlIcons.warning, size: ZlSize.iconField, color: accent),
            const SizedBox(width: ZlSpace.s2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.type.bodyBold.copyWith(color: accent)),
                  const SizedBox(height: ZlSpace.s1),
                  Text(message, style: context.type.bodyMedium.copyWith(color: c.ink)),
                  if (isBlocking) ...[
                    const SizedBox(height: ZlSpace.s1),
                    Text(PaymentSafetyCopy.blockedHint, style: context.type.bodyMedium.copyWith(color: c.ink)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
