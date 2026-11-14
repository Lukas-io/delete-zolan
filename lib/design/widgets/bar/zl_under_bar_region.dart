import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';

class ZlUnderBarRegion extends StatefulWidget {
  const ZlUnderBarRegion({super.key, this.top = 0, this.bottom = 0, required this.child});

  final double top;
  final double bottom;
  final Widget child;

  @override
  State<ZlUnderBarRegion> createState() => _ZlUnderBarRegionState();
}

class _ZlUnderBarRegionState extends State<ZlUnderBarRegion> {
  final GlobalKey _region = GlobalKey();

  bool _onMetrics(ScrollMetricsNotification notification) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      final render = _region.currentContext?.findRenderObject();
      if (render is _RenderUnderBarRegion) render.releaseViewports();
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _onMetrics,
      child: _UnderBarRegion(key: _region, top: widget.top, bottom: widget.bottom, child: widget.child),
    );
  }
}

class _UnderBarRegion extends SingleChildRenderObjectWidget {
  const _UnderBarRegion({super.key, required this.top, required this.bottom, required super.child});

  final double top;
  final double bottom;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderUnderBarRegion(top: top, bottom: bottom);

  @override
  void updateRenderObject(BuildContext context, _RenderUnderBarRegion renderObject) {
    renderObject
      ..top = top
      ..bottom = bottom;
  }
}

class _RenderUnderBarRegion extends RenderProxyBox {
  _RenderUnderBarRegion({required double top, required double bottom}) {
    _top = top;
    _bottom = bottom;
  }

  static const double _tolerance = 1;

  final LayerHandle<ClipRectLayer> _clipLayer = LayerHandle<ClipRectLayer>();
  final Set<RenderObject> _released = {};
  bool _isReleaseQueued = false;

  double _top = 0;
  double get top => _top;
  set top(double value) {
    if (value == _top) return;
    _top = value;
    markNeedsPaint();
  }

  double _bottom = 0;
  double get bottom => _bottom;
  set bottom(double value) {
    if (value == _bottom) return;
    _bottom = value;
    markNeedsPaint();
  }

  @override
  void performLayout() {
    super.performLayout();
    _queueRelease();
  }

  @override
  void detach() {
    _released.clear();
    super.detach();
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }

  void releaseViewports() {
    if (!attached || !hasSize) return;
    _visit(this);
  }

  void _visit(RenderObject node) {
    if (node is RenderAbstractViewport && node is RenderBox) {
      _release(node as RenderBox);
      return;
    }
    node.visitChildren(_visit);
  }

  void _release(RenderBox viewport) {
    if (!viewport.hasSize) return;
    final top = viewport.localToGlobal(Offset.zero, ancestor: this).dy;
    final isAligned = top.abs() <= _tolerance && (viewport.size.height - size.height).abs() <= _tolerance;
    final dynamic target = viewport;
    if (isAligned) {
      _released.add(viewport);
      if (target.clipBehavior != Clip.none) target.clipBehavior = Clip.none;
    } else if (_released.remove(viewport)) {
      target.clipBehavior = Clip.hardEdge;
    }
  }

  bool get _hasReclippedViewport {
    _released.removeWhere((viewport) => !viewport.attached);
    for (final viewport in _released) {
      final dynamic target = viewport;
      if (viewport.attached && target.clipBehavior != Clip.none) return true;
    }
    return false;
  }

  void _queueRelease() {
    if (_isReleaseQueued) return;
    _isReleaseQueued = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isReleaseQueued = false;
      releaseViewports();
    });
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_hasReclippedViewport) _queueRelease();
    final clip = Rect.fromLTRB(0, -_top, size.width, size.height + _bottom);
    _clipLayer.layer = context.pushClipRect(needsCompositing, offset, clip, super.paint, oldLayer: _clipLayer.layer);
  }
}
