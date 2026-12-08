import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/account_controller.dart';
import 'package:zolan/controller/account/bank_accounts_controller.dart';
import 'package:zolan/controller/account/beneficiaries_controller.dart';
import 'package:zolan/controller/account/business_account_controller.dart';
import 'package:zolan/controller/account/change_password_controller.dart';
import 'package:zolan/controller/account/change_pin_controller.dart';
import 'package:zolan/controller/account/delete_account_controller.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:zolan/controller/account/devices_controller.dart';
import 'package:zolan/controller/account/notification_settings_controller.dart';
import 'package:zolan/controller/account/security_controller.dart';
import 'package:zolan/controller/account/statement_controller.dart';
import 'package:zolan/controller/account/two_factor_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/home/transactions_controller.dart';
import 'package:zolan/core/config/zl_links.dart';
import 'package:zolan/core/copy/account_copy.dart';
// TODO(off-design): hidden until the new design includes it
// import 'package:zolan/core/data/device_repository.dart';
import 'package:zolan/core/data/bank_account_repository.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/core/router/zl_flow_scope.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:flutter/widgets.dart';
import 'package:zolan/view/account/account_activity_screen.dart';
import 'package:zolan/view/account/two_factor/two_factor_code_screen.dart';
import 'package:zolan/view/account/two_factor/two_factor_done_screen.dart';
import 'package:zolan/view/account/two_factor/two_factor_intro_screen.dart';
import 'package:zolan/view/account/two_factor/two_factor_scan_screen.dart';
import 'package:zolan/view/account/account_home_screen.dart';
import 'package:zolan/view/shell/account_side_view.dart';
import 'package:zolan/view/home/transactions_screen.dart';
import 'package:zolan/view/account/account_verification_screen.dart';
import 'package:zolan/view/account/bank_accounts_screen.dart';
import 'package:zolan/view/account/business_details_screen.dart';
import 'package:zolan/view/account/edit_industry_screen.dart';
import 'package:zolan/view/account/beneficiaries_screen.dart';
import 'package:zolan/view/account/edit_address_screen.dart';
import 'package:zolan/view/account/edit_next_of_kin_screen.dart';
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
    builder: (context, state) =>
        const AccountSideView(personal: AccountHomeScreen(), business: AccountHomeScreen(isBusiness: true)),
  );

  static Widget _editAddress() {
    if (Get.find<SessionController>().isBusiness) {
      final business = Get.find<BusinessAccountController>();
      return EditAddressScreen(initial: business.addressFields, onSave: business.saveAddress, notice: business.notice);
    }
    final account = Get.find<AccountController>();
    return EditAddressScreen(
      initial: account.addressFields,
      onSave: account.saveAddress,
      notice: account.notice,
      fieldErrors: account.fieldErrors,
    );
  }

  @override
  List<RouteBase> get routes => [
    ZlRoute(path: AccountRoutes.personalDetails, builder: (context, state) => const PersonalDetailsScreen()),
    ZlRoute(path: AccountRoutes.businessDetails, builder: (context, state) => const BusinessDetailsScreen()),
    ZlRoute(path: AccountRoutes.editIndustry, builder: (context, state) => const EditIndustryScreen()),
    ZlRoute(path: AccountRoutes.editAddress, builder: (context, state) => _editAddress()),
    ZlRoute(path: AccountRoutes.editNextOfKin, builder: (context, state) => const EditNextOfKinScreen()),
    ZlFlowRoute<BankAccountsController>(
      path: AccountRoutes.bankAccounts,
      create: (state) => BankAccountsController(Get.find<BankAccountRepository>()),
      builder: (context, state) => const BankAccountsScreen(),
    ),
    ZlFlowRoute<BeneficiariesController>(
      path: AccountRoutes.beneficiaries,
      create: (state) => BeneficiariesController(Get.find<UserRepository>()),
      builder: (context, state) => const BeneficiariesScreen(),
    ),
    ZlRoute(path: AccountRoutes.verification, builder: (context, state) => const AccountVerificationScreen()),
    ZlFlowRoute<SecurityController>(
      path: AccountRoutes.security,
      create: (state) => SecurityController(),
      builder: (context, state) => const SecurityScreen(),
    ),
    ZlFlowRoute<ChangePasswordController>(
      path: AccountRoutes.changePassword,
      create: (state) => ChangePasswordController(Get.find<SessionRepository>()),
      builder: (context, state) => const ChangePasswordScreen(),
    ),
    ZlFlowRoute<ChangePinController>(
      path: AccountRoutes.changePin,
      create: (state) => ChangePinController(Get.find<SessionRepository>()),
      builder: (context, state) => const ChangePinScreen(),
    ),
    ZlFlowRoute<TwoFactorController>(
      path: AccountRoutes.twoFactor,
      create: (state) => TwoFactorController(Get.find<UserRepository>(), Get.find<SessionController>()),
      builder: (context, state) => const TwoFactorIntroScreen(),
    ),
    ZlFlowRoute<TwoFactorController>(
      path: AccountRoutes.twoFactorScan,
      create: (state) => TwoFactorController(Get.find<UserRepository>(), Get.find<SessionController>()),
      builder: (context, state) => const TwoFactorScanScreen(),
    ),
    ZlFlowRoute<TwoFactorController>(
      path: AccountRoutes.twoFactorCode,
      create: (state) => TwoFactorController(Get.find<UserRepository>(), Get.find<SessionController>()),
      builder: (context, state) => const TwoFactorCodeScreen(),
    ),
    ZlFlowRoute<TwoFactorController>(
      path: AccountRoutes.twoFactorDone,
      create: (state) => TwoFactorController(Get.find<UserRepository>(), Get.find<SessionController>()),
      builder: (context, state) => const TwoFactorDoneScreen(),
    ),
    // TODO(off-design): hidden until the new design includes it
    // ZlRoute(path: AccountRoutes.devices, builder: (context, state) => const DevicesScreen()),
    ZlFlowRoute<NotificationSettingsController>(
      path: AccountRoutes.notificationSettings,
      create: (state) => NotificationSettingsController(Get.find<UserRepository>()),
      builder: (context, state) => const NotificationSettingsScreen(),
    ),
    ZlRoute(path: AccountRoutes.activity, builder: (context, state) => const AccountActivityScreen()),
    ZlFlowRoute<StatementController>(
      path: AccountRoutes.statement,
      create: (state) => StatementController(Get.find<TransactionRepository>()),
      builder: (context, state) => const StatementScreen(),
    ),
    ZlFlowRoute<TransactionsController>(
      path: AccountRoutes.transactions,
      create: (state) => TransactionsController(Get.find<TransactionRepository>()),
      builder: (context, state) => const TransactionsScreen(),
    ),
    ZlRoute(path: AccountRoutes.support, builder: (context, state) => const SupportScreen()),
    ZlRoute(
      path: AccountRoutes.terms,
      builder: (context, state) => const ZlWebScreen(title: AccountCopy.termsTitle, url: ZlLinks.terms),
    ),
    ZlRoute(
      path: AccountRoutes.privacy,
      builder: (context, state) => const ZlWebScreen(title: AccountCopy.privacyTitle, url: ZlLinks.privacy),
    ),
    ZlFlowRoute<DeleteAccountController>(
      path: AccountRoutes.deleteAccount,
      create: (state) => DeleteAccountController(Get.find<SessionRepository>(), Get.find<SessionController>()),
      builder: (context, state) => const DeleteAccountScreen(),
    ),
  ];

  @override
  void bind() {
    Get.lazyPut<BusinessAccountController>(
      () => BusinessAccountController(Get.find<BusinessRepository>(), Get.find<SessionController>()),
      fenix: true,
    );
    Get.lazyPut<AccountController>(
      () => AccountController(Get.find<UserRepository>(), Get.find<SessionController>()),
      fenix: true,
    );
    // TODO(off-design): hidden until the new design includes it
    // Get.lazyPut<DevicesController>(() => DevicesController(Get.find<DeviceRepository>()), fenix: true);
  }
}
