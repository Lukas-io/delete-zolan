import 'package:flutter/material.dart';
import 'package:zolan/design/format/zl_numbers.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';

class ZlCount extends StatelessWidget {
  const ZlCount({super.key, required this.value, required this.style});

  final int value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) => ZlRoll(text: ZlNumbers.grouped(value), style: style);
}

class ZlRoll extends StatelessWidget {
  const ZlRoll({super.key, required this.text, required this.style, this.maxLines = 1});

  static final RegExp _countPattern = RegExp(r'^[^A-Za-z]*[0-9][^A-Za-z]*[KMB]?$');

  final String text;
  final TextStyle style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    if (context.reducesMotion || !_countPattern.hasMatch(text)) {
      final plain = Text(text, style: style, maxLines: maxLines);
      return maxLines == 1 ? _fit(plain) : plain;
    }
    final glyphs = text.characters.toList();
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: _fit(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < glyphs.length; i++)
              _RollGlyph(key: ValueKey(glyphs.length - 1 - i), glyph: glyphs[i], style: style),
          ],
        ),
      ),
    );
  }

  Widget _fit(Widget child) => FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: child);
}

class _RollGlyph extends StatefulWidget {
  const _RollGlyph({super.key, required this.glyph, required this.style});

  final String glyph;
  final TextStyle style;

  @override
  State<_RollGlyph> createState() => _RollGlyphState();
}

class _RollGlyphState extends State<_RollGlyph> with SingleTickerProviderStateMixin {
  static const double _travel = 0.55;

  late final AnimationController _controller = AnimationController(vsync: this, duration: ZlMotion.standard, value: 1);
  String _previous = '';
  double _direction = 1;

  @override
  void didUpdateWidget(_RollGlyph old) {
    super.didUpdateWidget(old);
    if (old.glyph == widget.glyph || context.reducesMotion) return;
    _previous = old.glyph;
    _direction = _isDescending(old.glyph, widget.glyph) ? -1 : 1;
    _controller.forward(from: 0);
  }

  bool _isDescending(String from, String to) {
    final a = int.tryParse(from);
    final b = int.tryParse(to);
    return a != null && b != null && b < a;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _glyph(String glyph, {required double offset, required double opacity}) => FractionalTranslation(
    translation: Offset(0, offset),
    child: Opacity(
      opacity: opacity.clamp(0.0, 1.0),
      child: Text(glyph, style: widget.style, maxLines: 1),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        if (_controller.isCompleted) return Text(widget.glyph, style: widget.style, maxLines: 1);
        final t = ZlMotion.springSmooth.transform(_controller.value);
        final fade = ZlMotion.fadeCurve.transform(_controller.value);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            _glyph(widget.glyph, offset: _direction * _travel * (1 - t), opacity: fade),
            Positioned(
              left: 0,
              top: 0,
              child: _glyph(_previous, offset: -_direction * _travel * t, opacity: 1 - fade),
            ),
          ],
        );
      },
    );
  }
}
