import 'package:get/get.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/core/services/zl_countries.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/core/services/zl_biometric_offer.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/data/config_repository.dart';
import 'package:zolan/core/data/data_module.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/permissions_repository.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/router/common_routes.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/router.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/core/security/zl_device_signals.dart';
import 'package:zolan/core/security/zl_pin_login.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/core/security/zl_temp_files.dart';
import 'package:zolan/core/services/zl_remote_config.dart';
import 'package:zolan/design/widgets/zl_pin_sheet.dart';
import 'package:zolan/core/services/zl_pin_rules.dart';

class AppModule implements ZolanModule {
  const AppModule();

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: CommonRoutes.pinSheet,
      parentNavigatorKey: rootNavigatorKey,
      redirect: (context, state) => state.extra is ZlPinSheetArgs<Object?> ? null : HomeRoutes.home,
      pageBuilder: (context, state) => ZlPage<Object?>(
        key: state.pageKey,
        name: CommonRoutes.pinSheet,
        fullscreenDialog: true,
        child: ZlPinSheet<Object?>(args: state.extra! as ZlPinSheetArgs<Object?>),
      ),
    ),
  ];

  @override
  void bind() {
    ZlData.register();
    final hub = Get.put(ZlSessionHub(), permanent: true);
    hub.register('tokens', (_) => ZlSecureStore.instance.clear());
    hub.register('userScope', (_) => ZlUserScope.resetAll());
    hub.register('tempFiles', (_) => ZlTempFiles.purge());
    MockLatency.onSessionEnd = hub.endFor;
    Get.put(SessionController(Get.find<SessionRepository>(), hub), permanent: true);
    final biometrics = Get.put(ZlBiometrics(ZlSecureStore.instance, hub), permanent: true);
    Get.put(ZlBiometricOffer(ZlSecureStore.instance, biometrics), permanent: true);
    final pinLogin = Get.put(ZlPinLogin(ZlSecureStore.instance, biometrics, hub), permanent: true);
    Get.put(ZlAppLock(Get.find<SessionController>(), pinLogin), permanent: true);
    final signals = Get.put(ZlDeviceSignals(Get.find<PermissionsRepository>()), permanent: true);
    Get.put(ZlCountries(Get.find<ConfigRepository>()), permanent: true);
    Get.put(ZlPinRules(Get.find<SessionRepository>()), permanent: true);
    final config = Get.put(ZlRemoteConfig(Get.find<ConfigRepository>(), signals), permanent: true);
    final guard = Get.put(ZlMoneyGuard(Get.find<PermissionsRepository>(), config, signals), permanent: true);
    hub.register('permissions', (_) => guard.clear());
  }
}
