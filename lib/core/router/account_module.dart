import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/account/account_transactions_controller.dart';
import 'package:zolan/controller/account/beneficiaries_controller.dart';
import 'package:zolan/controller/account/delete_account_controller.dart';
import 'package:zolan/controller/account/devices_controller.dart';
import 'package:zolan/controller/account/notification_settings_controller.dart';
import 'package:zolan/controller/account/security_controller.dart';
import 'package:zolan/controller/account/statement_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/config/zl_links.dart';
import 'package:zolan/core/copy/account_copy.dart';
import 'package:zolan/core/data/device_repository.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/account/account_activity_screen.dart';
import 'package:zolan/view/account/account_home_screen.dart';
import 'package:zolan/view/account/account_transactions_screen.dart';
import 'package:zolan/view/account/account_verification_screen.dart';
import 'package:zolan/view/account/beneficiaries_screen.dart';
import 'package:zolan/view/account/change_password_screen.dart';
import 'package:zolan/view/account/change_pin_screen.dart';
import 'package:zolan/view/account/delete_account_screen.dart';
import 'package:zolan/view/account/devices_screen.dart';
import 'package:zolan/view/account/notification_settings_screen.dart';
import 'package:zolan/view/account/personal_details_screen.dart';
import 'package:zolan/view/account/security_screen.dart';
import 'package:zolan/view/account/statement_screen.dart';
import 'package:zolan/view/account/support_screen.dart';
import 'package:zolan/view/common/zl_web_screen.dart';

class AccountModule implements ZolanModule {
  const AccountModule();

  static final GoRoute tabRoute = GoRoute(
    path: AccountRoutes.account,
    builder: (context, state) => const AccountHomeScreen(),
  );

  @override
  List<RouteBase> get routes => [
    GoRoute(path: AccountRoutes.personalDetails, builder: (context, state) => const PersonalDetailsScreen()),
    GoRoute(path: AccountRoutes.beneficiaries, builder: (context, state) => const BeneficiariesScreen()),
    GoRoute(path: AccountRoutes.verification, builder: (context, state) => const AccountVerificationScreen()),
    GoRoute(path: AccountRoutes.security, builder: (context, state) => const SecurityScreen()),
    GoRoute(path: AccountRoutes.changePassword, builder: (context, state) => const ChangePasswordScreen()),
    GoRoute(path: AccountRoutes.changePin, builder: (context, state) => const ChangePinScreen()),
    GoRoute(path: AccountRoutes.devices, builder: (context, state) => const DevicesScreen()),
    GoRoute(path: AccountRoutes.notificationSettings, builder: (context, state) => const NotificationSettingsScreen()),
    GoRoute(path: AccountRoutes.activity, builder: (context, state) => const AccountActivityScreen()),
    GoRoute(path: AccountRoutes.statement, builder: (context, state) => const StatementScreen()),
    GoRoute(path: AccountRoutes.transactions, builder: (context, state) => const AccountTransactionsScreen()),
    GoRoute(path: AccountRoutes.support, builder: (context, state) => const SupportScreen()),
    GoRoute(
      path: AccountRoutes.terms,
      builder: (context, state) => const ZlWebScreen(title: AccountCopy.termsTitle, url: ZlLinks.terms),
    ),
    GoRoute(
      path: AccountRoutes.privacy,
      builder: (context, state) => const ZlWebScreen(title: AccountCopy.privacyTitle, url: ZlLinks.privacy),
    ),
    GoRoute(path: AccountRoutes.deleteAccount, builder: (context, state) => const DeleteAccountScreen()),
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
    Get.lazyPut<DevicesController>(() => DevicesController(Get.find<DeviceRepository>()), fenix: true);
    Get.lazyPut<StatementController>(() => StatementController(Get.find<TransactionRepository>()), fenix: true);
    Get.lazyPut<AccountTransactionsController>(
      () => AccountTransactionsController(Get.find<TransactionRepository>()),
      fenix: true,
    );
    Get.lazyPut<DeleteAccountController>(
      () => DeleteAccountController(Get.find<SessionRepository>(), Get.find<SessionController>()),
      fenix: true,
    );
  }
}
