import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/router/zolan_module.dart';

class BusinessModule implements ZolanModule {
  const BusinessModule();

  static const Widget Function()? homeScreen = null;
  static const Widget Function()? accountScreen = null;

  @override
  List<RouteBase> get routes => const [];

  @override
  void bind() {}
}
