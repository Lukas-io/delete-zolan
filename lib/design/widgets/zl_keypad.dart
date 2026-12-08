import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/motion/zl_press_scale.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_metrics.dart';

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
                    child: ZlKeypadKey(label: row[i], onTap: () => _tap(row[i])),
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
                  child: hasDecimal ? ZlKeypadKey(label: '.', onTap: () => _tap('.')) : Center(child: bottomLeft),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ZlKeypadKey(label: '0', onTap: () => _tap('0')),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: ZlKeypadKey(
                  icon: ZlIcons.eraser,
                  semanticLabel: context.strings.commonBackspace,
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

class ZlKeypadKey extends StatefulWidget {
  const ZlKeypadKey({super.key, this.label, this.icon, this.semanticLabel, required this.onTap});

  final String? label;
  final ZlIcons? icon;
  final String? semanticLabel;
  final VoidCallback onTap;

  @override
  State<ZlKeypadKey> createState() => _ZlKeypadKeyState();
}

class _ZlKeypadKeyState extends State<ZlKeypadKey> {
  final Set<int> _pointers = {};

  void _down(PointerDownEvent event) {
    widget.onTap();
    setState(() => _pointers.add(event.pointer));
  }

  void _release(PointerEvent event) {
    if (_pointers.contains(event.pointer)) setState(() => _pointers.remove(event.pointer));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      label: widget.semanticLabel ?? widget.label,
      onTap: widget.onTap,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _down,
        onPointerUp: _release,
        onPointerCancel: _release,
        child: ZlPressScale(
          isPressed: _pointers.isNotEmpty,
          pressedScale: 0.92,
          child: SizedBox(
            height: ZlSize.keypadRow,
            child: Center(
              child: widget.icon != null
                  ? ZlIcon(widget.icon!, size: 24, color: c.inkBlack)
                  : ExcludeSemantics(
                      child: Text(widget.label!, style: context.type.h4.copyWith(color: c.inkBlack)),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
