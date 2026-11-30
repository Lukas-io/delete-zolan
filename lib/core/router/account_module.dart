import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/account/beneficiaries_controller.dart';
import 'package:zolan/controller/account/delete_account_controller.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:zolan/controller/account/devices_controller.dart';
import 'package:zolan/controller/account/notification_settings_controller.dart';
import 'package:zolan/controller/account/security_controller.dart';
import 'package:zolan/controller/account/statement_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/config/zl_links.dart';
import 'package:zolan/core/copy/account_copy.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:zolan/core/data/device_repository.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/account/account_activity_screen.dart';
import 'package:zolan/view/account/account_home_screen.dart';
import 'package:zolan/view/home/transactions_screen.dart';
import 'package:zolan/view/account/account_verification_screen.dart';
import 'package:zolan/view/account/beneficiaries_screen.dart';
import 'package:zolan/view/account/change_password_screen.dart';
import 'package:zolan/view/account/change_pin_screen.dart';
import 'package:zolan/view/account/delete_account_screen.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:zolan/view/account/devices_screen.dart';
import 'package:zolan/view/account/notification_settings_screen.dart';
import 'package:zolan/view/account/personal_details_screen.dart';
import 'package:zolan/view/account/security_screen.dart';
import 'package:zolan/view/account/statement_screen.dart';
import 'package:zolan/view/account/support_screen.dart';
import 'package:zolan/view/common/zl_web_screen.dart';
import 'package:zolan/core/router/zl_nav.dart';

class AccountModule implements ZolanModule {
  const AccountModule();

  static final GoRoute tabRoute = GoRoute(
    path: AccountRoutes.account,
    builder: (context, state) => const AccountHomeScreen(),
  );

  @override
  List<RouteBase> get routes => [
    ZlRoute(path: AccountRoutes.personalDetails, builder: (context, state) => const PersonalDetailsScreen()),
    ZlRoute(path: AccountRoutes.beneficiaries, builder: (context, state) => const BeneficiariesScreen()),
    ZlRoute(path: AccountRoutes.verification, builder: (context, state) => const AccountVerificationScreen()),
    ZlRoute(path: AccountRoutes.security, builder: (context, state) => const SecurityScreen()),
    ZlRoute(path: AccountRoutes.changePassword, builder: (context, state) => const ChangePasswordScreen()),
    ZlRoute(path: AccountRoutes.changePin, builder: (context, state) => const ChangePinScreen()),
    // TODO(off-design): hidden until the new design includes it
    // ZlRoute(path: AccountRoutes.devices, builder: (context, state) => const DevicesScreen()),
    ZlRoute(path: AccountRoutes.notificationSettings, builder: (context, state) => const NotificationSettingsScreen()),
    ZlRoute(path: AccountRoutes.activity, builder: (context, state) => const AccountActivityScreen()),
    ZlRoute(path: AccountRoutes.statement, builder: (context, state) => const StatementScreen()),
    ZlRoute(path: AccountRoutes.transactions, builder: (context, state) => const TransactionsScreen()),
    ZlRoute(path: AccountRoutes.support, builder: (context, state) => const SupportScreen()),
    ZlRoute(
      path: AccountRoutes.terms,
      builder: (context, state) => const ZlWebScreen(title: AccountCopy.termsTitle, url: ZlLinks.terms),
    ),
    ZlRoute(
      path: AccountRoutes.privacy,
      builder: (context, state) => const ZlWebScreen(title: AccountCopy.privacyTitle, url: ZlLinks.privacy),
    ),
    ZlRoute(path: AccountRoutes.deleteAccount, builder: (context, state) => const DeleteAccountScreen()),
  ];

  @override
  void bind() {
    Get.lazyPut<AccountController>(
      () => AccountController(Get.find<UserRepository>(), Get.find<SessionController>()),
      fenix: true,
    );
    Get.lazyPut<BeneficiariesController>(() => BeneficiariesController(Get.find<UserRepository>()), fenix: true);
    Get.lazyPut<NotificationSettingsController>(
      () => NotificationSettingsController(Get.find<UserRepository>()),
      fenix: true,
    );
    Get.lazyPut<SecurityController>(() => SecurityController(Get.find<SessionRepository>()), fenix: true);
    // TODO(off-design): hidden until the new design includes it
    // Get.lazyPut<DevicesController>(() => DevicesController(Get.find<DeviceRepository>()), fenix: true);
    Get.lazyPut<StatementController>(() => StatementController(Get.find<TransactionRepository>()), fenix: true);
    Get.lazyPut<DeleteAccountController>(
      () => DeleteAccountController(Get.find<SessionRepository>(), Get.find<SessionController>()),
      fenix: true,
    );
  }
}
