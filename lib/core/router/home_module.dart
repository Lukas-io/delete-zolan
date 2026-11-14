import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/home/home_controller.dart';
import 'package:zolan/controller/home/kyc_controller.dart';
import 'package:zolan/controller/home/notifications_controller.dart';
import 'package:zolan/controller/home/transaction_detail_controller.dart';
import 'package:zolan/controller/home/transactions_controller.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/home/home_screen.dart';
import 'package:zolan/view/home/kyc_screen.dart';
import 'package:zolan/view/home/notifications_screen.dart';
import 'package:zolan/view/home/transaction_detail_screen.dart';
import 'package:zolan/view/home/transactions_screen.dart';
import 'package:zolan/core/router/zl_nav.dart';

class HomeModule implements ZolanModule {
  const HomeModule();

  static final GoRoute tabRoute = GoRoute(
    path: HomeRoutes.home,
    builder: (context, state) => const HomeScreen(),
  );

  @override
  List<RouteBase> get routes => [
    ZlRoute(path: HomeRoutes.notifications, builder: (context, state) => const NotificationsScreen()),
    ZlRoute(path: HomeRoutes.kyc, builder: (context, state) => const KycScreen()),
    ZlRoute(path: HomeRoutes.transactions, builder: (context, state) => const TransactionsScreen()),
    ZlRoute(
      path: HomeRoutes.transactionDetail,
      builder: (context, state) => TransactionDetailScreen(transactionId: state.pathParameters['id']!),
    ),
  ];

  @override
  void bind() {
    final wallets = Get.find<WalletRepository>();
    final transactions = Get.find<TransactionRepository>();
    final users = Get.find<UserRepository>();
    Get.lazyPut(() => HomeController(wallets, transactions, users), fenix: true);
    Get.lazyPut(() => NotificationsController(transactions), fenix: true);
    Get.lazyPut(() => TransactionsController(transactions), fenix: true);
    Get.lazyPut(() => TransactionDetailController(transactions), fenix: true);
    Get.lazyPut(() => KycController(users), fenix: true);
  }
}
