import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class ZlBalancedText extends StatelessWidget {
  const ZlBalancedText(
    this.text, {
    super.key,
    required this.style,
    this.textAlign = TextAlign.center,
    this.maxLines,
    this.overflow,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    return _Balanced(
      span: TextSpan(text: text, style: style),
      textAlign: textAlign,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      child: Text(text, style: style, textAlign: textAlign, maxLines: maxLines, overflow: overflow),
    );
  }
}

class _Balanced extends SingleChildRenderObjectWidget {
  const _Balanced({
    required this.span,
    required this.textAlign,
    required this.textDirection,
    required this.textScaler,
    required super.child,
  });

  final TextSpan span;
  final TextAlign textAlign;
  final TextDirection textDirection;
  final TextScaler textScaler;

  @override
  _RenderBalanced createRenderObject(BuildContext context) =>
      _RenderBalanced(span, textAlign, textDirection, textScaler);

  @override
  void updateRenderObject(BuildContext context, _RenderBalanced renderObject) {
    renderObject
      ..span = span
      ..textAlign = textAlign
      ..textDirection = textDirection
      ..textScaler = textScaler;
  }
}

class _RenderBalanced extends RenderShiftedBox {
  _RenderBalanced(this._span, this._textAlign, this._textDirection, this._textScaler) : super(null);

  TextSpan _span;
  TextAlign _textAlign;
  TextDirection _textDirection;
  TextScaler _textScaler;

  set span(TextSpan value) {
    if (value == _span) return;
    _span = value;
    markNeedsLayout();
  }

  set textAlign(TextAlign value) {
    if (value == _textAlign) return;
    _textAlign = value;
    markNeedsLayout();
  }

  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  set textScaler(TextScaler value) {
    if (value == _textScaler) return;
    _textScaler = value;
    markNeedsLayout();
  }

  double _balancedWidth(double full) {
    final painter = TextPainter(
      text: _span,
      textAlign: _textAlign,
      textDirection: _textDirection,
      textScaler: _textScaler,
    );
    int lines(double width) {
      painter.layout(maxWidth: width);
      return painter.computeLineMetrics().length;
    }

    final target = lines(full);
    var width = full;
    if (target > 1) {
      var low = full / 2;
      var high = full;
      while (high - low > 2) {
        final mid = (low + high) / 2;
        if (lines(mid) > target) {
          low = mid;
        } else {
          high = mid;
        }
      }
      width = high;
    }
    painter.dispose();
    return width;
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    final full = constraints.maxWidth;
    final width = full.isFinite ? _balancedWidth(full) : full;
    child.layout(constraints.loosen().copyWith(maxWidth: width), parentUsesSize: true);
    final boxWidth = full.isFinite ? full : child.size.width;
    size = constraints.constrain(Size(boxWidth, child.size.height));
    final isLeading = _textAlign == TextAlign.start || _textAlign == TextAlign.left;
    (child.parentData! as BoxParentData).offset = Offset(isLeading ? 0 : (size.width - child.size.width) / 2, 0);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    final childSize = child.getDryLayout(constraints.loosen());
    final width = constraints.maxWidth.isFinite ? constraints.maxWidth : childSize.width;
    return constraints.constrain(Size(width, childSize.height));
  }
}
