import 'package:flutter/material.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlBanner extends StatelessWidget {
  const ZlBanner({super.key, required this.title, required this.body, this.onTap, this.art});

  final String title;
  final String body;
  final VoidCallback? onTap;
  final Widget? art;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlPressable(
      onTap: onTap,
      pressedScale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(ZlSpace.s4),
        decoration: BoxDecoration(color: c.banner, borderRadius: BorderRadius.circular(ZlRadius.card)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: context.type.h6.copyWith(color: c.onBrand)),
                  const SizedBox(height: 2),
                  Text(body, style: context.type.small.copyWith(color: c.bannerMuted)),
                ],
              ),
            ),
            if (art != null) ...[const SizedBox(width: ZlSpace.s3), art!],
          ],
        ),
      ),
    );
  }
}
