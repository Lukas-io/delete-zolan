import 'package:flutter/material.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_pressable.dart';

class ZlKeypad extends StatelessWidget {
  const ZlKeypad({super.key, required this.onDigit, required this.onDelete, this.bottomLeft, this.hasDecimal = false});

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final Widget? bottomLeft;
  final bool hasDecimal;

  static const List<List<String>> _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: ZlSpace.s2),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in _rows) ...[
            Row(
              children: [
                for (var i = 0; i < row.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _Key(label: row[i], onTap: () => _tap(row[i])),
                  ),
                ],
              ],
            ),
            const SizedBox(height: ZlSpace.s2),
          ],
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: ZlSize.keypadRow,
                  child: hasDecimal ? _Key(label: '.', onTap: () => _tap('.')) : Center(child: bottomLeft),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _Key(label: '0', onTap: () => _tap('0')),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _Key(
                  icon: ZlIcons.eraser,
                  semanticLabel: Copy.backspace,
                  onTap: () {
                    ZlHaptics.selectionChanged();
                    onDelete();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _tap(String digit) {
    ZlHaptics.selectionChanged();
    onDigit(digit);
  }
}

class _Key extends StatelessWidget {
  const _Key({this.label, this.icon, this.semanticLabel, required this.onTap});

  final String? label;
  final ZlIcons? icon;
  final String? semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ZlPressable(
      onTap: onTap,
      pressedScale: 0.92,
      semanticLabel: semanticLabel ?? label,
      child: SizedBox(
        height: ZlSize.keypadRow,
        child: Center(
          child: icon != null
              ? ZlIcon(icon!, size: 24, color: c.inkBlack)
              : Text(label!, style: context.type.h4.copyWith(color: c.inkBlack)),
        ),
      ),
    );
  }
}
