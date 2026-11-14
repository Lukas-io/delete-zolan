import 'package:flutter/material.dart';
import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_divider.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

class PaymentOrDivider extends StatelessWidget {
  const PaymentOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: ZlDivider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s2),
          child: Text(PaymentCopy.or, style: context.type.bodyMedium),
        ),
        const Expanded(child: ZlDivider()),
      ],
    );
  }
}

class PaymentUploadBox extends StatelessWidget {
  const PaymentUploadBox({
    super.key,
    required this.onTap,
    this.isLoading = false,
  });

  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: PaymentCopy.uploadQr,
      excludeSemantics: true,
      child: ZlPressable(
        onTap: isLoading ? null : onTap,
        pressedScale: 0.99,
        child: CustomPaint(
          painter: _DashedBorderPainter(
            color: c.lineStrong,
            radius: ZlRadius.card,
          ),
          child: Padding(
            padding: const EdgeInsets.all(ZlSpace.s4),
            child: Row(
              children: [
                isLoading
                    ? ZlSpinner(color: c.ink, size: 24)
                    : ZlIcon(ZlIcons.upload, size: 24, color: c.ink),
                const SizedBox(width: ZlSpace.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(PaymentCopy.uploadQr, style: context.type.bodyBold),
                      Text(
                        PaymentCopy.uploadQrHint,
                        style: context.type.bodyMedium.copyWith(
                          color: c.inkSubtle,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  static const double _dash = 6;
  static const double _gap = 4;

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(metric.extractPath(distance, distance + _dash), paint);
        distance += _dash + _gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
