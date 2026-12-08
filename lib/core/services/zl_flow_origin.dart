import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

abstract final class ZlFlowOrigin {
  static String? _location;

  static void mark(BuildContext context) => _location = GoRouterState.of(context).uri.toString();

  static void clear() => _location = null;

  static String takeOr(String fallback) {
    final location = _location ?? fallback;
    clear();
    return location;
  }
}
