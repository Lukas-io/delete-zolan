import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/zl_nav.dart';

class ZlFlowScope<T extends GetxController> extends StatefulWidget {
  const ZlFlowScope({super.key, required this.create, required this.child});

  final T Function() create;
  final Widget child;

  @override
  State<ZlFlowScope<T>> createState() => _ZlFlowScopeState<T>();
}

class _ZlFlowScopeState<T extends GetxController> extends State<ZlFlowScope<T>> {
  @override
  void initState() {
    super.initState();
    _ZlFlowHolds.retain<T>(widget.create);
  }

  @override
  void dispose() {
    _ZlFlowHolds.release<T>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

// TODO(suggest): two live flows of the same controller type share one instance, key the holds by route if that is ever needed
abstract final class _ZlFlowHolds {
  static final Map<Type, int> _holds = {};

  static void retain<T extends GetxController>(T Function() create) {
    final held = _holds[T] ?? 0;
    _holds[T] = held + 1;
    if (held > 0 && Get.isRegistered<T>()) return;
    if (Get.isRegistered<T>()) Get.delete<T>(force: true);
    Get.put<T>(create());
  }

  static void release<T extends GetxController>() {
    final remaining = (_holds[T] ?? 1) - 1;
    if (remaining > 0) {
      _holds[T] = remaining;
      return;
    }
    _holds.remove(T);
    if (Get.isRegistered<T>()) Get.delete<T>(force: true);
  }
}

class ZlFlowRoute<T extends GetxController> extends ZlRoute {
  ZlFlowRoute({
    required super.path,
    required T Function(GoRouterState state) create,
    required Widget Function(BuildContext context, GoRouterState state) builder,
    super.parentNavigatorKey,
  }) : super(
         builder: (context, state) => ZlFlowScope<T>(create: () => create(state), child: builder(context, state)),
       );
}
