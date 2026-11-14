import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/wallet/add_money_controller.dart';
import 'package:zolan/controller/wallet/convert_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet_group.dart';
import 'package:zolan/view/wallet/account_details_screen.dart';
import 'package:zolan/view/wallet/add_money_screen.dart';
import 'package:zolan/view/wallet/convert_screen.dart';
import 'package:zolan/view/wallet/convert_success_screen.dart';
import 'package:zolan/view/wallet/get_account_screen.dart';
import 'package:zolan/view/wallet/wallet_detail_screen.dart';
import 'package:zolan/view/wallet/wallets_screen.dart';
import 'package:zolan/view/wallet/widgets/wallet_sheet_page.dart';

class WalletModule implements ZolanModule {
  const WalletModule();

  static Currency _currencyOf(GoRouterState state) => Currency.fromCode(state.pathParameters['currency']!);

  static Currency _extraCurrency(GoRouterState state) {
    final extra = state.extra;
    return extra is Currency ? extra : Currency.ngn;
  }

  @override
  List<RouteBase> get routes => [
    GoRoute(
      path: WalletRoutes.wallets,
      pageBuilder: (context, state) => WalletSheetPage<void>(key: state.pageKey, child: const WalletsScreen()),
    ),
    GoRoute(
      path: WalletRoutes.walletDetail,
      builder: (context, state) => WalletDetailScreen(currency: _currencyOf(state)),
    ),
    GoRoute(
      path: WalletRoutes.getAccount,
      pageBuilder: (context, state) {
        final currency = _currencyOf(state);
        final screen = GetAccountScreen(currency: currency);
        if (currency.needsBvn) return MaterialPage<bool>(key: state.pageKey, child: screen);
        return WalletSheetPage<bool>(key: state.pageKey, child: screen);
      },
    ),
    GoRoute(
      path: WalletRoutes.accountDetails,
      pageBuilder: (context, state) =>
          WalletSheetPage<void>(key: state.pageKey, child: AccountDetailsScreen(currency: _currencyOf(state))),
    ),
    GoRoute(
      path: WalletRoutes.addMoney,
      pageBuilder: (context, state) =>
          WalletSheetPage<void>(key: state.pageKey, child: AddMoneyScreen(currency: _extraCurrency(state))),
    ),
    GoRoute(path: WalletRoutes.convert, builder: (context, state) => ConvertScreen(currency: _extraCurrency(state))),
    GoRoute(path: WalletRoutes.convertSuccess, builder: (context, state) => const ConvertSuccessScreen()),
  ];

  @override
  void bind() {
    Get.lazyPut<WalletController>(
      () => WalletController(Get.find<WalletRepository>(), Get.find<TransactionRepository>(), Get.find<UserRepository>()),
      fenix: true,
    );
    Get.lazyPut<AddMoneyController>(
      () => AddMoneyController(Get.find<WalletRepository>(), Get.find<WalletController>()),
      fenix: true,
    );
    Get.lazyPut<ConvertController>(
      () => ConvertController(Get.find<WalletRepository>(), Get.find<WalletController>(), Get.find<ZlMoneyIntent>()),
      fenix: true,
    );
  }
}
