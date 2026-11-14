import 'package:flutter/widgets.dart';
import 'package:zolan/core/services/keyboard/zl_keyboard.dart';

List<NavigatorObserver> zlNavigatorObservers() => [RouteDepthObserver(), ZlKeyboardRelease()];

class RouteDepthObserver extends NavigatorObserver {
  static int depth = 0;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => depth++;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => depth--;

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => depth--;
}
