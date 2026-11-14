import 'package:get/get.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/login_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/config_repository.dart';
import 'package:zolan/core/data/data_module.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/permissions_repository.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/core/security/zl_device_signals.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/core/security/zl_temp_files.dart';
import 'package:zolan/core/services/zl_remote_config.dart';

class AppModule implements ZolanModule {
  const AppModule();

  @override
  List<RouteBase> get routes => const [];

  @override
  void bind() {
    ZlData.register();
    final hub = Get.put(ZlSessionHub(), permanent: true);
    hub.register('tokens', (_) => ZlSecureStore.instance.clear());
    ZlUserScope.register('login_form', _resetLoginForm);
    hub.register('userScope', (_) => ZlUserScope.resetAll());
    hub.register('tempFiles', (_) => ZlTempFiles.purge());
    MockLatency.onSessionEnd = hub.endFor;
    Get.put(SessionController(Get.find<SessionRepository>(), hub), permanent: true);
    Get.put(ZlBiometrics(ZlSecureStore.instance, hub), permanent: true);
    Get.put(ZlAppLock(Get.find<SessionController>()), permanent: true);
    final signals = Get.put(ZlDeviceSignals(Get.find<PermissionsRepository>()), permanent: true);
    final config = Get.put(ZlRemoteConfig(Get.find<ConfigRepository>(), signals), permanent: true);
    final guard = Get.put(ZlMoneyGuard(Get.find<PermissionsRepository>(), config, signals), permanent: true);
    hub.register('permissions', (_) => guard.clear());
  }

  void _resetLoginForm() {
    if (Get.isRegistered<LoginController>()) Get.find<LoginController>().reset();
  }
}
