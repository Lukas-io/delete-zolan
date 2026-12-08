import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/widgets/zl_sheet.dart';

Future<void> showLogoutSheet(BuildContext context) async {
  final confirmed = await showZlConfirmSheet(
    context,
    title: context.strings.accountLogoutTitle,
    body: context.strings.accountLogoutBody,
    confirmLabel: context.strings.accountLogoutConfirm,
  );
  if (!confirmed) return;
  await Get.find<SessionController>().logout();
}
