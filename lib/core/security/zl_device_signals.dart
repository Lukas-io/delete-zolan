import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/config/zl_env.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/permissions_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/log/zl_log.dart';
import 'package:zolan/core/security/zl_integrity_policy.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/model/common/device_signals.dart';

class ZlDeviceSignals extends GetxService implements ZlIntegrityEffects {
  ZlDeviceSignals(this._repository);

  final PermissionsRepository _repository;

  final Rx<IntegrityLevel> level = IntegrityLevel.clean.obs;
  final Rxn<IntegrityLevel> bannerLevel = Rxn<IntegrityLevel>();
  final RxBool isMoneyBlocked = false.obs;
  final RxBool isRestrictedByServer = false.obs;
  final RxInt reportCount = 0.obs;
  final RxString appVersion = ''.obs;

  String get platform => switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    _ => defaultTargetPlatform.name,
  };

  @override
  void onInit() {
    super.onInit();
    unawaited(_start());
  }

  Future<void> assess() => ZlIntegrityPolicy.respond(_detect(), this);

  void flagServerRestriction() => isRestrictedByServer.value = true;

  Future<ZlSignalReport> currentReport() async {
    return ZlSignalReport(
      deviceId: await ZlSecureStore.instance.loadDeviceId(),
      platform: platform,
      appVersion: appVersion.value,
      integrity: level.value,
    );
  }

  Future<void> _start() async {
    final info = await PackageInfo.fromPlatform();
    appVersion.value = info.version;
    if (ZlEnv.usesMocks) ever<MockDeviceIntegrity>(MockSwitches.deviceIntegrity, (_) => unawaited(assess()));
    if (Get.isRegistered<SessionController>()) {
      ever<AuthStatus>(Get.find<SessionController>().status, (status) {
        if (status == AuthStatus.signedIn) unawaited(assess());
      });
    }
    await assess();
  }

  IntegrityLevel _detect() {
    final detected = ZlEnv.usesMocks ? _fromMock(MockSwitches.deviceIntegrity.value) : IntegrityLevel.clean;
    level.value = detected;
    return detected;
  }

  IntegrityLevel _fromMock(MockDeviceIntegrity value) => IntegrityLevel.values.byName(value.name);

  @override
  Future<void> report(IntegrityLevel level) async {
    try {
      await _repository.reportSignals(await currentReport());
      reportCount.value++;
    } on ZlApiException catch (error) {
      ZlLog.warn('device_signals.report_failed', {'code': error.code.wire});
    }
  }

  @override
  void showBanner(IntegrityLevel level) => bannerLevel.value = level;

  @override
  void blockMoneyActions(IntegrityLevel level) => isMoneyBlocked.value = true;

  @override
  Future<void> signOut(IntegrityLevel level) async {
    if (!Get.isRegistered<ZlSessionHub>()) return;
    await Get.find<ZlSessionHub>().end(ZlSessionEndReason.deviceRevoked);
  }

  @override
  void clear() {
    bannerLevel.value = null;
    isMoneyBlocked.value = false;
  }
}
