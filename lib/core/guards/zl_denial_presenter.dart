import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/guards/zl_verify_entry.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/security/zl_device_signals.dart';
import 'package:zolan/core/services/zl_remote_config.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/view/common/guard_notice_sheet.dart';

abstract final class ZlDenialPresenter {
  static Future<bool> present(BuildContext context, ZlGuardDenial denial) async {
    switch (denial.code) {
      case ZlErrorCode.kycTierRequired:
        await _verify(context);
        return false;
      case ZlErrorCode.upgradeRequired:
        Get.find<ZlRemoteConfig>().requireUpdate();
        return false;
      case ZlErrorCode.deviceRestricted:
        Get.find<ZlDeviceSignals>().flagServerRestriction();
        await _notice(
          context,
          ZlL10n.strings.guardDeviceRestrictedTitle,
          denial.message ?? ZlL10n.strings.guardDeviceRestrictedBody,
        );
        return false;
      case ZlErrorCode.channelDisabled:
        await _notice(
          context,
          ZlL10n.strings.guardChannelDisabledTitle,
          denial.message ?? ZlL10n.strings.guardChannelDisabledBody,
        );
        return false;
      case ZlErrorCode.maintenance:
        await _notice(
          context,
          ZlL10n.strings.guardMaintenanceTitle,
          denial.message ?? ZlL10n.strings.guardMaintenanceBody,
        );
        return false;
      case ZlErrorCode.offline:
        return _unavailable(context);
      default:
        await _notice(
          context,
          ZlL10n.strings.commonSomethingWentWrong,
          denial.message ?? ZlL10n.strings.commonSomethingWentWrong,
        );
        return false;
    }
  }

  static Future<void> _verify(BuildContext context) async {
    await ZlVerifyEntry.gate(context);
    Get.find<ZlMoneyGuard>().invalidate();
  }

  static Future<bool> _unavailable(BuildContext context) {
    return showGuardNoticeSheet(
      context,
      title: ZlL10n.strings.guardUnavailableTitle,
      body: ZlL10n.strings.guardUnavailableBody,
      primaryLabel: ZlL10n.strings.commonTryAgain,
      secondaryLabel: ZlL10n.strings.commonClose,
      icon: ZlIcons.warning,
    );
  }

  static Future<void> _notice(BuildContext context, String title, String body) {
    return showGuardNoticeSheet(context, title: title, body: body, primaryLabel: ZlL10n.strings.commonClose);
  }
}
