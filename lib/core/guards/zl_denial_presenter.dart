import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/guard_copy.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/security/zl_device_signals.dart';
import 'package:zolan/core/services/zl_remote_config.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/view/common/guard_notice_sheet.dart';
import 'package:zolan/view/home/widgets/home_verify_sheet.dart';

abstract final class ZlDenialPresenter {
  static Future<bool> present(BuildContext context, ZlGuardDenial denial) async {
    switch (denial.code) {
      case ZlErrorCode.kycRequired:
        await _verify(context);
        return false;
      case ZlErrorCode.upgradeRequired:
        Get.find<ZlRemoteConfig>().requireUpdate();
        return false;
      case ZlErrorCode.deviceRestricted:
        Get.find<ZlDeviceSignals>().flagServerRestriction();
        await _notice(context, GuardCopy.deviceRestrictedTitle, denial.message ?? GuardCopy.deviceRestrictedBody);
        return false;
      case ZlErrorCode.channelDisabled:
        await _notice(context, GuardCopy.channelDisabledTitle, denial.message ?? GuardCopy.channelDisabledBody);
        return false;
      case ZlErrorCode.maintenance:
        await _notice(context, GuardCopy.maintenanceTitle, denial.message ?? GuardCopy.maintenanceBody);
        return false;
      case ZlErrorCode.offline:
        return _unavailable(context);
      default:
        await _notice(context, Copy.somethingWentWrong, denial.message ?? Copy.somethingWentWrong);
        return false;
    }
  }

  static Future<void> _verify(BuildContext context) async {
    final wantsVerify = await showHomeVerifySheet(context);
    if (!wantsVerify || !context.mounted) return;
    await context.push(HomeRoutes.kyc);
    Get.find<ZlMoneyGuard>().invalidate();
  }

  static Future<bool> _unavailable(BuildContext context) {
    return showGuardNoticeSheet(
      context,
      title: GuardCopy.unavailableTitle,
      body: GuardCopy.unavailableBody,
      primaryLabel: GuardCopy.retry,
      secondaryLabel: GuardCopy.close,
      icon: ZlIcons.warning,
    );
  }

  static Future<void> _notice(BuildContext context, String title, String body) {
    return showGuardNoticeSheet(context, title: title, body: body, primaryLabel: GuardCopy.close);
  }
}
