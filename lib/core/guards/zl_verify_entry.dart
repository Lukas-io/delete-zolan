import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/router/business_routes.dart';
import 'package:zolan/view/common/guard_notice_sheet.dart';
import 'package:zolan/view/kyc/widgets/kyc_sheet.dart';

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
      title: ZlL10n.strings.guardKybRequiredTitle,
      body: ZlL10n.strings.guardKybRequiredBody,
      primaryLabel: ZlL10n.strings.guardKybRequiredAction,
    );
    if (wantsToVerify && context.mounted) await context.push<void>(BusinessRoutes.kyb);
  }
}
