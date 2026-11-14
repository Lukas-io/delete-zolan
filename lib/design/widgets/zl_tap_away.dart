import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class ZlTapAwayExempt extends StatelessWidget {
  const ZlTapAwayExempt({super.key, required this.child});

  final Widget child;

  static const Object _marker = Object();

  @override
  Widget build(BuildContext context) {
    return MetaData(metaData: _marker, behavior: HitTestBehavior.translucent, child: child);
  }
}

class ZlTapAwayFocusNode extends FocusNode {
  ZlTapAwayFocusNode({super.debugLabel});
}

class ZlTapAway extends StatefulWidget {
  const ZlTapAway({super.key, required this.child});

  final Widget child;

  @override
  State<ZlTapAway> createState() => _ZlTapAwayState();
}

class _ZlTapAwayState extends State<ZlTapAway> {
  static const double _tapSlop = 18;

  Offset? _downAt;
  bool _downInsideField = false;
  bool _downInsideExempt = false;

  bool _isInsideField(PointerEvent event) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, event.position, event.viewId);
    return result.path.any((entry) {
      final target = entry.target;
      return target is RenderEditable || (target is RenderTapRegion && target.groupId == EditableText);
    });
  }

  bool _isInsideExempt(PointerEvent event) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, event.position, event.viewId);
    return result.path.any((entry) {
      final target = entry.target;
      return target is RenderMetaData && target.metaData == ZlTapAwayExempt._marker;
    });
  }

  void _onDown(PointerDownEvent event) {
    _downAt = event.position;
    _downInsideField = _isInsideField(event);
    _downInsideExempt = _isInsideExempt(event);
  }

  void _onUp(PointerUpEvent event) {
    final start = _downAt;
    _downAt = null;
    if (start == null || _downInsideField || _downInsideExempt || (event.position - start).distance > _tapSlop) return;
    final focus = FocusManager.instance.primaryFocus;
    if (focus == null) return;
    if (focus is ZlTapAwayFocusNode || focus.context?.findAncestorWidgetOfExactType<EditableText>() != null) {
      focus.unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onDown,
      onPointerUp: _onUp,
      onPointerCancel: (_) => _downAt = null,
      child: widget.child,
    );
  }
}
