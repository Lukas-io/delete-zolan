import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/widgets/bar/zl_bar_motion.dart';
import 'package:zolan/design/widgets/bar/zl_bar_scope.dart';

enum ZlLargeTitleAlign { start, center }

class ZlLargeTitle extends StatefulWidget {
  const ZlLargeTitle(
    this.text, {
    super.key,
    this.inlineText,
    this.style,
    this.align = ZlLargeTitleAlign.start,
    this.stretches = true,
    this.child,
  });

  final String text;
  final String? inlineText;
  final TextStyle? style;
  final ZlLargeTitleAlign align;
  final bool stretches;
  final Widget? child;

  @override
  State<ZlLargeTitle> createState() => _ZlLargeTitleState();
}

class _ZlLargeTitleState extends State<ZlLargeTitle> {
  ZlBarController? _bar;
  ScrollPosition? _position;
  TextStyle _style = const TextStyle();
  TextScaler _textScaler = TextScaler.noScaling;
  double _maxScale = 1;
  bool _isMeasureQueued = false;

  bool get _isCentered => widget.align == ZlLargeTitleAlign.center;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _bar = ZlBarScope.maybeOf(context);
    _position = Scrollable.maybeOf(context, axis: Axis.vertical)?.position;
  }

  @override
  void dispose() {
    _bar?.release(this);
    super.dispose();
  }

  void _queueMeasure() {
    if (_isMeasureQueued || _bar == null) return;
    _isMeasureQueued = true;
    SchedulerBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    _isMeasureQueued = false;
    final bar = _bar;
    final position = _position;
    if (!mounted || bar == null || position == null) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    _maxScale = _stretchCeiling(box.size.width);
    bar.attach(
      this,
      ZlLargeTitleGeometry(
        top: viewport.getOffsetToReveal(box, 0).offset,
        height: box.size.height,
        barBottom: 0,
        inlineText: widget.inlineText ?? widget.text,
      ),
      position,
    );
  }

  double _stretchCeiling(double availableWidth) {
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: _style),
      textDirection: Directionality.of(context),
      textScaler: _textScaler,
      textAlign: _isCentered ? TextAlign.center : TextAlign.start,
    )..layout(maxWidth: availableWidth);
    final textWidth = painter.computeLineMetrics().fold<double>(0, (widest, line) => math.max(widest, line.width));
    painter.dispose();
    if (textWidth <= 0) return 1;
    return math.min(ZlBarMotion.stretchMax, availableWidth / textWidth);
  }

  double _scaleFor(double overscroll) {
    final scale = 1 + ZlBarMotion.stretchGain * overscroll / ZlBarMotion.stretchSpan;
    return scale.clamp(1.0, math.max(1.0, _maxScale));
  }

  @override
  Widget build(BuildContext context) {
    _style = widget.style ?? context.type.h4;
    _textScaler = MediaQuery.textScalerOf(context);
    _queueMeasure();
    final title = Semantics(
      header: true,
      child: widget.child ?? Text(widget.text, style: _style, textAlign: _isCentered ? TextAlign.center : null),
    );
    final bar = _bar;
    if (bar == null || !widget.stretches || context.reducesMotion) return title;
    return ValueListenableBuilder<double>(
      valueListenable: bar.overscroll,
      child: title,
      builder: (context, overscroll, child) => Transform.scale(
        scale: _scaleFor(overscroll),
        alignment: _isCentered ? Alignment.bottomCenter : Alignment.bottomLeft,
        child: child,
      ),
    );
  }
}
