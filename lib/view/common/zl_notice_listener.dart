import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/device_copy.dart';
import 'package:zolan/core/copy/lock_copy.dart';
import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/zl_notice.dart';

void showZlNotice(ZlNotice notice) {
  final detail = notice.detail;
  switch (notice.kind) {
    case ZlNoticeKind.failure:
      ZlToast.error(detail == null || detail.isEmpty ? Copy.somethingWentWrong : detail);
    case ZlNoticeKind.somethingWentWrong:
      ZlToast.error(Copy.somethingWentWrong);
    case ZlNoticeKind.passwordChanged:
      ZlToast.success(AccountCopy.passwordChanged);
    case ZlNoticeKind.pinChanged:
      ZlToast.success(AccountCopy.pinChanged);
    case ZlNoticeKind.biometricEnableFailed:
      ZlToast.error(LockCopy.enableFailed);
    case ZlNoticeKind.cardComingSoon:
      ZlToast.show(WalletCopy.cardComingSoon);
    case ZlNoticeKind.paymentReceived:
      ZlToast.success(WalletCopy.paymentReceived);
    case ZlNoticeKind.addMoneyFailed:
      ZlToast.error(WalletCopy.addMoneyFailed);
    case ZlNoticeKind.quoteFailed:
      ZlToast.error(WalletCopy.quoteFailed);
    case ZlNoticeKind.conversionFailed:
      ZlToast.error(detail == null || detail.isEmpty ? WalletCopy.conversionFailed : detail);
    case ZlNoticeKind.stepUpMethodUnavailable:
      ZlToast.error(StepUpCopy.methodUnavailable);
    case ZlNoticeKind.deviceRevoked:
      ZlToast.success(DeviceCopy.revoked);
    case ZlNoticeKind.otherDevicesRevoked:
      ZlToast.success(DeviceCopy.revokedOthers);
  }
}

mixin ZlNoticeListener<T extends StatefulWidget> on State<T> {
  final List<Worker> _noticeWorkers = [];

  void listenForNotices(Rxn<ZlNotice> source) {
    _noticeWorkers.add(
      ever<ZlNotice?>(source, (notice) {
        if (notice != null) showZlNotice(notice);
      }),
    );
  }

  @override
  void dispose() {
    for (final worker in _noticeWorkers) {
      worker.dispose();
    }
    super.dispose();
  }
}
