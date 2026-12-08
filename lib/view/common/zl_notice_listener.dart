import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/zl_notice.dart';

void showZlNotice(ZlNotice notice) {
  final detail = notice.detail;
  switch (notice.kind) {
    case ZlNoticeKind.failure:
      ZlToast.error(detail == null || detail.isEmpty ? ZlL10n.strings.commonSomethingWentWrong : detail);
    case ZlNoticeKind.somethingWentWrong:
      ZlToast.error(ZlL10n.strings.commonSomethingWentWrong);
    case ZlNoticeKind.passwordChanged:
      ZlToast.success(ZlL10n.strings.accountPasswordChanged);
    case ZlNoticeKind.pinChanged:
      ZlToast.success(ZlL10n.strings.accountPinChanged);
    case ZlNoticeKind.biometricEnableFailed:
      ZlToast.error(ZlL10n.strings.lockEnableFailed);
    case ZlNoticeKind.quoteFailed:
      ZlToast.error(ZlL10n.strings.walletQuoteFailed);
    case ZlNoticeKind.stepUpMethodUnavailable:
      ZlToast.error(ZlL10n.strings.stepUpMethodUnavailable);
    case ZlNoticeKind.deviceRevoked:
      ZlToast.success(ZlL10n.strings.deviceRevoked);
    case ZlNoticeKind.otherDevicesRevoked:
      ZlToast.success(ZlL10n.strings.deviceRevokedOthers);
    case ZlNoticeKind.addressReverification:
      ZlToast.success(ZlL10n.strings.accountAddressReverification);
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
