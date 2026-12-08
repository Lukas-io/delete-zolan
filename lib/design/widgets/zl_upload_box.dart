import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_swap.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';
import 'package:zolan/design/widgets/zl_spinner.dart';

class ZlUploadedFile {
  const ZlUploadedFile({required this.name, required this.extension, required this.sizeLabel});

  final String name;
  final String extension;
  final String sizeLabel;
}

class ZlUploadBox extends StatelessWidget {
  const ZlUploadBox({
    super.key,
    required this.title,
    required this.hint,
    required this.onPick,
    required this.onRemove,
    this.file,
    this.isBusy = false,
  });

  final String title;
  final String hint;
  final VoidCallback onPick;
  final VoidCallback onRemove;
  final ZlUploadedFile? file;
  final bool isBusy;

  static const double _minHeight = 66;

  @override
  Widget build(BuildContext context) {
    final current = file;
    return CustomPaint(
      foregroundPainter: _DashedBorderPainter(color: context.colors.control),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _minHeight),
        child: ZlSwap(
          value: current?.name,
          scaleFrom: 0.96,
          child: current == null
              ? _EmptyContent(title: title, hint: hint, isBusy: isBusy, onPick: onPick)
              : _FileContent(file: current, isBusy: isBusy, onRemove: onRemove),
        ),
      ),
    );
  }
}

class _EmptyContent extends StatelessWidget {
  const _EmptyContent({required this.title, required this.hint, required this.isBusy, required this.onPick});

  final String title;
  final String hint;
  final bool isBusy;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: ZlPressable.row(
        onTap: isBusy ? null : onPick,
        child: Padding(
          padding: const EdgeInsets.all(ZlSpace.s4),
          child: Row(
            children: [
              isBusy ? ZlSpinner(color: c.brand, size: 24) : ZlIcon(ZlIcons.upload, color: c.ink),
              const SizedBox(width: ZlSpace.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.type.bodyMedium),
                    Text(hint, style: context.type.bodyMedium.copyWith(color: c.inkSubtle)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileContent extends StatelessWidget {
  const _FileContent({required this.file, required this.isBusy, required this.onRemove});

  final ZlUploadedFile file;
  final bool isBusy;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.all(ZlSpace.s4),
      child: Row(
        children: [
          _FileGlyph(extension: file.extension),
          const SizedBox(width: ZlSpace.s4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(file.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.type.bodyMedium),
                Text(file.sizeLabel, style: context.type.bodyMedium.copyWith(color: c.inkSubtle)),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: Copy.remove,
            excludeSemantics: true,
            child: ZlPressable.text(
              onTap: isBusy
                  ? null
                  : () {
                      ZlHaptics.warning();
                      onRemove();
                    },
              child: SizedBox.square(
                dimension: ZlSize.leading,
                child: Center(
                  child: isBusy ? ZlSpinner(color: c.danger, size: 20) : ZlIcon(ZlIcons.trash, color: c.danger),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FileGlyph extends StatelessWidget {
  const _FileGlyph({required this.extension});

  final String extension;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.inkSubtle;
    return SizedBox(
      width: ZlSize.leading,
      height: ZlSize.leading,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ZlIcon(ZlIcons.document, color: color),
          Positioned(
            bottom: 0,
            child: Text(extension.toUpperCase(), style: context.type.smallMedium.copyWith(color: color, fontSize: 9)),
          ),
        ],
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  static const double _dash = 6;
  static const double _gap = 4;

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(ZlRadius.md)));
    for (final metric in outline.computeMetrics()) {
      for (var start = 0.0; start < metric.length; start += _dash + _gap) {
        canvas.drawPath(metric.extractPath(start, start + _dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter oldDelegate) => oldDelegate.color != color;
}
