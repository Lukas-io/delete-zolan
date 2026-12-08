import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/zl_nav.dart';

abstract final class ZlFlowOrigin {
  static List<String> _stack = const [];

  static void mark(BuildContext context) {
    _stack = GoRouter.of(context).routerDelegate.currentConfiguration.matches.map(_locationOf).toList();
  }

  static void clear() => _stack = const [];

  static void finish(BuildContext context, String fallback) {
    final stack = _stack.isEmpty ? [fallback] : _stack;
    clear();
    ZlNav.go(context, stack.first);
    final router = GoRouter.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final location in stack.skip(1)) {
        router.push(location);
      }
    });
  }

  static String _locationOf(RouteMatchBase match) {
    if (match is ImperativeRouteMatch) return match.matches.uri.toString();
    if (match is ShellRouteMatch) return _locationOf(match.matches.last);
    return match.matchedLocation;
  }
}
