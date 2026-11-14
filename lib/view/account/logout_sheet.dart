import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

Future<void> showLogoutSheet(BuildContext context) async {
  final confirmed = await showZlConfirmSheet(
    context,
    title: AccountCopy.logoutTitle,
    body: AccountCopy.logoutBody,
    confirmLabel: AccountCopy.logoutConfirm,
  );
  if (!confirmed || !context.mounted) return;
  await Get.find<SessionController>().logout();
  if (context.mounted) context.go(AuthRoutes.login);
}
