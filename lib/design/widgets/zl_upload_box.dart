import 'package:flutter/material.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

class ZlUploadBox extends StatelessWidget {
  const ZlUploadBox({
    super.key,
    required this.prompt,
    required this.hint,
    required this.onPick,
    this.fileName,
    this.fileSize,
    this.removeLabel,
    this.onRemove,
    this.isBusy = false,
  });

  static const double _dash = 5;

  final String prompt;
  final String hint;
  final VoidCallback onPick;
  final String? fileName;
  final String? fileSize;
  final String? removeLabel;
  final VoidCallback? onRemove;
  final bool isBusy;

  bool get _hasFile => fileName != null;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AnimatedSize(
      duration: ZlMotion.of(context, ZlMotion.standard),
      curve: ZlMotion.glideCurve,
      alignment: Alignment.topCenter,
      child: ZlSwap(
        value: _hasFile,
        scaleFrom: 0.96,
        child: CustomPaint(
          foregroundPainter: _DashedBorder(color: c.control, radius: ZlRadius.md),
          child: _hasFile ? _file(context) : _empty(context),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: prompt,
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: isBusy ? null : onPick,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: ZlSpace.s4, horizontal: ZlSpace.s4),
          child: Row(
            children: [
              isBusy ? ZlSpinner(color: c.brand, size: 24) : ZlIcon(ZlIcons.upload, color: c.brand),
              const SizedBox(width: ZlSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(prompt, style: context.type.bodyMedium),
                    Text(hint, style: context.type.small.copyWith(color: c.inkSubtle)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _file(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ZlSpace.s3, horizontal: ZlSpace.s4),
      child: Row(
        children: [
          ZlIcon(ZlIcons.document, color: c.inkSubtle),
          const SizedBox(width: ZlSpace.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(fileName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium),
                if (fileSize != null) Text(fileSize!, style: context.type.small.copyWith(color: c.inkSubtle)),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: removeLabel,
            excludeSemantics: true,
            child: ZlPressable.text(
              onTap: isBusy ? null : onRemove,
              child: isBusy ? ZlSpinner(color: c.danger, size: 24) : ZlIcon(ZlIcons.trash, color: c.danger),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += ZlUploadBox._dash * 2) {
        canvas.drawPath(metric.extractPath(start, start + ZlUploadBox._dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder oldDelegate) => oldDelegate.color != color || oldDelegate.radius != radius;
}
