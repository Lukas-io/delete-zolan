import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/wallet/account_request_controller.dart';
import 'package:zolan/controller/wallet/add_money_controller.dart';
import 'package:zolan/controller/wallet/bank_account_form_controller.dart';
import 'package:zolan/controller/wallet/convert_controller.dart';
import 'package:zolan/controller/wallet/wallet_address_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/controller/wallet/wallet_detail_controller.dart';
import 'package:zolan/controller/wallet/wallets_list_controller.dart';
import 'package:zolan/controller/wallet/withdraw_controller.dart';
import 'package:zolan/core/data/bank_account_repository.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/router/wallet_routes.dart';
import 'package:zolan/core/router/zl_flow_scope.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/view/wallet/account_details_screen.dart';
import 'package:zolan/view/wallet/add_bank_account_screen.dart';
import 'package:zolan/view/wallet/add_money_screen.dart';
import 'package:zolan/view/wallet/convert_screen.dart';
import 'package:zolan/view/wallet/convert_success_screen.dart';
import 'package:zolan/view/wallet/get_account_screen.dart';
import 'package:zolan/view/wallet/wallet_address_screen.dart';
import 'package:zolan/view/wallet/wallet_detail_screen.dart';
import 'package:zolan/view/wallet/wallets_screen.dart';
import 'package:zolan/view/wallet/withdraw_amount_screen.dart';
import 'package:zolan/view/wallet/withdraw_screen.dart';
import 'package:zolan/view/wallet/withdraw_success_screen.dart';
import 'package:zolan/view/wallet/widgets/wallet_sheet_page.dart';

class WalletModule implements ZolanModule {
  const WalletModule();

  static Currency _currencyOf(GoRouterState state) =>
      Currency.fromCode(state.pathParameters[WalletRoutes.currencyParam]!);

  static Currency _queryCurrency(GoRouterState state) {
    final code = state.uri.queryParameters[WalletRoutes.currencyParam];
    return code == null ? Currency.ngn : Currency.fromCode(code);
  }

  static ConvertController _convertFor(GoRouterState state) {
    return ConvertController(
      Get.find<WalletRepository>(),
      Get.find<WalletController>(),
      Get.find<ZlMoneyIntent>(),
      _queryCurrency(state),
    );
  }

  static WithdrawController _withdrawFor(GoRouterState state) {
    return WithdrawController(
      Get.find<BankAccountRepository>(),
      Get.find<WalletRepository>(),
      Get.find<WalletController>(),
      Get.find<ZlMoneyIntent>(),
      _currencyOf(state),
      accountId: state.uri.queryParameters[WalletRoutes.accountParam],
    );
  }

  @override
  List<RouteBase> get routes => [
    ZlFlowRoute<WalletsListController>(
      path: WalletRoutes.wallets,
      create: (state) => WalletsListController(Get.find<WalletController>(), Get.find<WalletRepository>()),
      builder: (context, state) => const WalletsScreen(),
    ),
    ZlFlowRoute<WalletDetailController>(
      path: WalletRoutes.walletDetail,
      create: (state) => WalletDetailController(Get.find<WalletController>(), _currencyOf(state)),
      builder: (context, state) => const WalletDetailScreen(),
    ),
    GoRoute(
      path: WalletRoutes.getAccount,
      pageBuilder: (context, state) {
        final currency = _currencyOf(state);
        final screen = ZlFlowScope<AccountRequestController>(
          create: () =>
              AccountRequestController(currency, Get.find<WalletController>(), Get.find<WalletRepository>()),
          child: const GetAccountScreen(),
        );
        return WalletSheetPage<bool>(key: state.pageKey, child: screen);
      },
    ),
    GoRoute(
      path: WalletRoutes.accountDetails,
      pageBuilder: (context, state) => WalletSheetPage<void>(
        key: state.pageKey,
        child: AccountDetailsScreen(currency: _currencyOf(state)),
      ),
    ),
    ZlFlowRoute<WalletAddressController>(
      path: WalletRoutes.walletAddress,
      create: (state) => WalletAddressController(Get.find<WalletRepository>(), _currencyOf(state)),
      builder: (context, state) => const WalletAddressScreen(),
    ),
    GoRoute(
      path: WalletRoutes.addMoney,
      pageBuilder: (context, state) => WalletSheetPage<void>(
        key: state.pageKey,
        child: ZlFlowScope<AddMoneyController>(
          create: () =>
              AddMoneyController(Get.find<WalletController>(), Get.find<SessionController>(), _queryCurrency(state)),
          child: const AddMoneyScreen(),
        ),
      ),
    ),
    ZlFlowRoute<ConvertController>(
      path: WalletRoutes.convert,
      create: _convertFor,
      builder: (context, state) => const ConvertScreen(),
    ),
    ZlFlowRoute<ConvertController>(
      path: WalletRoutes.convertSuccess,
      create: _convertFor,
      builder: (context, state) => const ConvertSuccessScreen(),
    ),
    GoRoute(
      path: WalletRoutes.withdraw,
      pageBuilder: (context, state) => WalletSheetPage<void>(
        key: state.pageKey,
        child: ZlFlowScope<WithdrawController>(create: () => _withdrawFor(state), child: const WithdrawScreen()),
      ),
    ),
    ZlFlowRoute<WithdrawController>(
      path: WalletRoutes.withdrawAmount,
      create: _withdrawFor,
      builder: (context, state) => const WithdrawAmountScreen(),
    ),
    ZlFlowRoute<WithdrawController>(
      path: WalletRoutes.withdrawSuccess,
      create: _withdrawFor,
      builder: (context, state) => const WithdrawSuccessScreen(),
    ),
    ZlFlowRoute<BankAccountFormController>(
      path: WalletRoutes.addBankAccount,
      create: (state) => BankAccountFormController(Get.find<BankAccountRepository>(), Get.find<SessionController>()),
      builder: (context, state) => const AddBankAccountScreen(),
    ),
  ];

  @override
  void bind() {
    Get.lazyPut<WalletController>(
      () => WalletController(Get.find<WalletRepository>(), Get.find<TransactionRepository>()),
      fenix: true,
    );
  }
}
