import 'package:go_router/go_router.dart';

abstract interface class ZolanModule {
  List<RouteBase> get routes;

  void bind();
}
