import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

Future<void> showLogoutSheet(BuildContext context) async {
  await _confirmAndLogout(
    context,
    title: context.strings.accountLogoutTitle,
    body: context.strings.accountLogoutBody,
    confirmLabel: context.strings.accountLogoutConfirm,
  );
}

Future<void> showSwitchAccountSheet(BuildContext context, {required String title, required String body}) async {
  await _confirmAndLogout(context, title: title, body: body, confirmLabel: context.strings.accountSwitchConfirm);
}

Future<void> _confirmAndLogout(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
}) async {
  final confirmed = await showZlConfirmSheet(context, title: title, body: body, confirmLabel: confirmLabel);
  if (!confirmed) return;
  await Get.find<SessionController>().logout();
}
