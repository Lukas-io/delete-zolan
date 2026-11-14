import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

final class ZlKeyboard with WidgetsBindingObserver {
  ZlKeyboard._();

  static final ZlKeyboard instance = ZlKeyboard._();

  static const double _fallbackFraction = 0.378;
  static const double _minKeyboard = 120;
  static const Duration _settleWait = Duration(milliseconds: 140);

  final ValueNotifier<double> _inset = ValueNotifier(0);
  final Map<bool, double> _remembered = {};
  bool _isInstalled = false;
  Timer? _settleTimer;

  ValueListenable<double> get inset => _inset;

  bool get isOpen => _inset.value > 0;

  void install() {
    if (_isInstalled) return;
    _isInstalled = true;
    WidgetsBinding.instance.addObserver(this);
    _read();
  }

  @override
  void didChangeMetrics() => _read();

  void _read() {
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    if (view == null) return;
    final next = view.viewInsets.bottom / view.devicePixelRatio;
    final previous = _inset.value;
    _settleTimer?.cancel();
    if (next >= _minKeyboard && next >= previous) {
      final key = _isPortrait(view);
      _settleTimer = Timer(_settleWait, () => _remembered[key] = next);
    }
    _inset.value = next;
  }

  static bool _isPortrait(ui.FlutterView view) => view.physicalSize.height >= view.physicalSize.width;

  static double heightOf(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final remembered = instance._remembered[size.height >= size.width];
    return remembered ?? size.height * _fallbackFraction;
  }

  static double progressOf(BuildContext context) {
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    if (inset <= 0) return 0;
    return (inset / math.max(inset, heightOf(context))).clamp(0.0, 1.0);
  }
}

class ZlKeyboardRelease extends NavigatorObserver {
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => _release(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => _release(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) _release(oldRoute);
  }

  void _release(Route<dynamic> route) {
    final subtree = route is ModalRoute ? route.subtreeContext : null;
    final focus = FocusManager.instance.primaryFocus;
    final focusContext = focus?.context;
    if (subtree == null || focus == null || focusContext == null || !_isInside(focusContext, subtree)) return;
    focus.unfocus();
  }

  static bool _isInside(BuildContext inner, BuildContext outer) {
    var found = false;
    inner.visitAncestorElements((element) {
      found = element == outer;
      return !found;
    });
    return found;
  }
}
