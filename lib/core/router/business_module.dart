import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/business/kyb_controller.dart';
import 'package:zolan/controller/business/team_controller.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/data/team_repository.dart';
import 'package:zolan/core/router/business_routes.dart';
import 'package:zolan/core/router/zl_flow_scope.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/business/kyb/kyb_screen.dart';
import 'package:zolan/view/business/team/team_member_form_screen.dart';
import 'package:zolan/view/business/team/team_screen.dart';

class BusinessModule implements ZolanModule {
  const BusinessModule();

  static const Widget Function()? homeScreen = null;
  static const Widget Function()? accountScreen = null;

  @override
  List<RouteBase> get routes => [
    ZlFlowRoute<KybController>(
      path: BusinessRoutes.kyb,
      create: (state) => KybController(Get.find<BusinessRepository>()),
      builder: (context, state) => const KybScreen(),
    ),
    ZlFlowRoute<TeamController>(
      path: BusinessRoutes.team,
      create: (state) => TeamController(Get.find<TeamRepository>(), Get.find<BusinessRepository>()),
      builder: (context, state) => const TeamScreen(),
    ),
    ZlRoute(path: BusinessRoutes.teamAdd, builder: (context, state) => const TeamMemberFormScreen()),
    ZlRoute(
      path: BusinessRoutes.teamEdit,
      builder: (context, state) => TeamMemberFormScreen(memberId: state.pathParameters['id']),
    ),
  ];

  @override
  void bind() {}
}
