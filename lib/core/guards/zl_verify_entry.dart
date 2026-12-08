import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/copy/guard_copy.dart';
import 'package:zolan/core/router/business_routes.dart';
import 'package:zolan/view/common/guard_notice_sheet.dart';
import 'package:zolan/view/home/widgets/kyc_sheet.dart';

abstract final class ZlVerifyEntry {
  static bool get _isBusiness => Get.find<SessionController>().isBusiness;

  static Future<void> open(BuildContext context) async {
    if (_isBusiness) return context.push<void>(BusinessRoutes.kyb);
    await showKycSheet(context);
  }

  static Future<void> gate(BuildContext context) async {
    if (!_isBusiness) return showKycSheet(context);
    // TODO(design): N120 Business gate copy
    final wantsToVerify = await showGuardNoticeSheet(
      context,
      title: GuardCopy.kybRequiredTitle,
      body: GuardCopy.kybRequiredBody,
      primaryLabel: GuardCopy.kybRequiredAction,
    );
    if (wantsToVerify && context.mounted) await context.push<void>(BusinessRoutes.kyb);
  }
}
