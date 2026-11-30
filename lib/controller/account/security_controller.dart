import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/copy/lock_copy.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/model/common/zl_notice.dart';

class SecurityController extends GetxController with WidgetsBindingObserver, ZlNotices {
  SecurityController({ZlBiometrics? biometrics}) : _biometrics = biometrics ?? Get.find<ZlBiometrics>();

  final ZlBiometrics _biometrics;

  final RxBool isBiometricAvailable = false.obs;
  final RxBool isChangingBiometrics = false.obs;

  RxBool get isBiometricEnabled => _biometrics.isEnabled;

  String get biometricTitle => LockCopy.unlockWith(_biometrics.kind.value.label);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    unawaited(refreshBiometrics());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refreshBiometrics());
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  Future<void> refreshBiometrics() async {
    await _biometrics.load();
    isBiometricAvailable.value = await _biometrics.isAvailable() || _biometrics.isEnabled.value;
  }

  // TODO(design): the biometrics switch is hidden, so Face ID unlock only works for users who turned it on earlier
  Future<void> setBiometricUnlock(bool value) async {
    if (isChangingBiometrics.value) return;
    isChangingBiometrics.value = true;
    try {
      if (!value) {
        await _biometrics.disable();
        return;
      }
      if (!await _biometrics.enable()) notify(ZlNoticeKind.biometricEnableFailed);
    } finally {
      isChangingBiometrics.value = false;
    }
  }
}
