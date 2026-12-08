import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/account/kyc_flow_controller.dart';
import 'package:zolan/controller/home/home_controller.dart';
import 'package:zolan/controller/home/notifications_controller.dart';
import 'package:zolan/controller/home/transaction_detail_controller.dart';
import 'package:zolan/controller/home/transactions_controller.dart';
import 'package:zolan/controller/referral/referral_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/data/referral_repository.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/zl_flow_scope.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/home/home_screen.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/view/account/account_verification_screen.dart';
import 'package:zolan/view/home/kyc_screen.dart';
import 'package:zolan/view/home/notifications_screen.dart';
import 'package:zolan/view/referral/referral_screen.dart';
import 'package:zolan/view/home/transaction_detail_screen.dart';
import 'package:zolan/view/home/transactions_screen.dart';
import 'package:zolan/controller/home/kyc_controller.dart';

class HomeModule implements ZolanModule {
  const HomeModule();

  static final GoRoute tabRoute = GoRoute(
    path: HomeRoutes.home,
    builder: (context, state) => const HomeScreen(),
  );

  static KycController createKycController() {
    return KycController(Get.find<UserRepository>(), Get.find<SessionController>());
  }

  @override
  List<RouteBase> get routes => [
    ZlFlowRoute<NotificationsController>(
      path: HomeRoutes.notifications,
      create: (state) => NotificationsController(Get.find<TransactionRepository>()),
      builder: (context, state) => const NotificationsScreen(),
    ),
    ZlFlowRoute<ReferralController>(
      path: HomeRoutes.rewards,
      create: (state) => ReferralController(Get.find<ReferralRepository>()),
      builder: (context, state) => const ReferralScreen(),
    ),
    ZlFlowRoute<KycController>(
      path: HomeRoutes.kyc,
      create: (state) => createKycController(),
      builder: (context, state) => const AccountVerificationScreen(),
    ),
    ZlFlowRoute<KycFlowController>(
      path: HomeRoutes.kycLevel,
      create: (state) => KycFlowController(
        KycLevelKind.fromSlug(state.pathParameters['level'])!,
        Get.find<UserRepository>(),
        Get.find<SessionController>(),
      ),
      builder: (context, state) => const KycScreen(),
    ),
    ZlFlowRoute<TransactionsController>(
      path: HomeRoutes.transactions,
      create: (state) => TransactionsController(Get.find<TransactionRepository>()),
      builder: (context, state) => const TransactionsScreen(),
    ),
    ZlFlowRoute<TransactionDetailController>(
      path: HomeRoutes.transactionDetail,
      create: (state) => TransactionDetailController(Get.find<TransactionRepository>(), state.pathParameters['id']!),
      builder: (context, state) => TransactionDetailScreen(transactionId: state.pathParameters['id']!),
    ),
  ];

  @override
  void bind() {
    Get.lazyPut(
      () => HomeController(
        Get.find<WalletRepository>(),
        Get.find<WalletController>(),
        Get.find<TransactionRepository>(),
        Get.find<UserRepository>(),
        Get.find<BusinessRepository>(),
        Get.find<SessionController>(),
      ),
      fenix: true,
    );
  }
}
