import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/core/data/config_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/log/zl_log.dart';
import 'package:zolan/core/security/zl_device_signals.dart';
import 'package:zolan/model/common/app_config.dart';
import 'package:zolan/model/common/payment_channel.dart';

class ZlRemoteConfig extends GetxService with WidgetsBindingObserver {
  ZlRemoteConfig(this._repository, this._signals);

  static const Duration minRefreshGap = kDebugMode ? Duration.zero : Duration(minutes: 5);

  final ConfigRepository _repository;
  final ZlDeviceSignals _signals;

  final Rxn<AppConfig> config = Rxn<AppConfig>();
  final RxBool isUpdateForced = false.obs;
  DateTime? _fetchedAt;
  Future<void>? _inflight;

  bool get needsUpdate {
    if (isUpdateForced.value) return true;
    final current = config.value;
    final installed = _signals.appVersion.value;
    if (current == null || installed.isEmpty) return false;
    return isVersionOlder(installed, current.minSupportedVersion);
  }

  bool get isMaintenance => config.value?.isMaintenance ?? false;

  bool get isConvertDisabled => config.value?.isConvertDisabled ?? false;

  Set<PaymentChannel> get disabledChannels => config.value?.disabledChannels ?? const {};

  AppTimings get timings => config.value?.timings ?? AppTimings.fallback;

  UploadRules get uploads => config.value?.uploads ?? UploadRules.fallback;

  SupportContacts get support => config.value?.support ?? SupportContacts.fallback;

  static ZlRemoteConfig get to => Get.find<ZlRemoteConfig>();

  String? get notice => config.value?.notice;

  String? get updateUrl => config.value?.updateUrl;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    unawaited(refresh(force: true));
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(refresh());
  }

  void requireUpdate() => isUpdateForced.value = true;

  Future<void> refresh({bool force = false}) {
    final running = _inflight;
    if (running != null) return running;
    final last = _fetchedAt;
    if (!force && last != null && DateTime.now().difference(last) < minRefreshGap) return Future<void>.value();
    return _inflight = _fetch().whenComplete(() => _inflight = null);
  }

  Future<void> _fetch() async {
    try {
      config.value = await _repository.load();
      _fetchedAt = DateTime.now();
    } on ZlApiException catch (error) {
      ZlLog.warn('remote_config.fetch_failed', {'code': error.code.wire});
    }
  }

  static bool isVersionOlder(String installed, String minimum) {
    final have = _parts(installed);
    final need = _parts(minimum);
    final length = have.length > need.length ? have.length : need.length;
    for (var i = 0; i < length; i++) {
      final a = i < have.length ? have[i] : 0;
      final b = i < need.length ? need[i] : 0;
      if (a != b) return a < b;
    }
    return false;
  }

  static List<int> _parts(String version) =>
      version.split('+').first.split('.').map((part) => int.tryParse(part) ?? 0).toList(growable: false);
}
