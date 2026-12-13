import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/core/services/zl_stale_guard.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';

class WalletController extends GetxController with ZlLoads {
  WalletController(this._wallets, this._transactions);

  // TODO(api): GAPS S113, filters and cursor paging should be served, the phone filters the latest 200
  static const int historyLimit = 200;
  static const int recentCount = 5;
  static const String _scopeName = 'wallets';

  final WalletRepository _wallets;
  final TransactionRepository _transactions;
  final ZlStaleGuard _loads = ZlStaleGuard();

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<Wallet> wallets = <Wallet>[].obs;
  final RxList<TransactionRecord> history = <TransactionRecord>[].obs;
  final Rxn<Money> total = Rxn<Money>();
  final RxBool isBalanceHidden = false.obs;

  StreamSubscription<void>? _changes;

  List<Wallet> get ranked => Wallet.ranked(wallets);

  List<TransactionRecord> get recent => history.take(recentCount).toList();

  @override
  void onInit() {
    super.onInit();
    _changes = _wallets.changes.listen((_) => load(isQuiet: true));
    ZlUserScope.register(_scopeName, reset);
  }

  @override
  void onClose() {
    ZlUserScope.unregister(_scopeName);
    _loads.cancel();
    _changes?.cancel();
    super.onClose();
  }

  Wallet walletOf(Currency currency) {
    for (final wallet in wallets) {
      if (wallet.currency == currency) return wallet;
    }
    return Wallet(currency: currency, balance: Money.zero(currency));
  }

  List<TransactionRecord> historyOf(Currency currency) {
    return [
      for (final record in history)
        if (record.currency == currency || record.counterAmount?.currency == currency) record,
    ];
  }

  void toggleBalance() => isBalanceHidden.toggle();

  void reset() {
    _loads.cancel();
    wallets.clear();
    history.clear();
    total.value = null;
    isBalanceHidden.value = false;
    state.value = LoadState.idle;
  }

  Future<void> load({bool isQuiet = false}) {
    final ticket = _loads.begin();
    final hasData = wallets.isNotEmpty;
    return trackLoad(
      state,
      () => (
        _wallets.getWallets(),
        _wallets.getTotalBalanceUsd(),
        _transactions.getTransactions(limit: historyLimit),
      ).wait,
      apply: (fetched) {
        wallets.assignAll(fetched.$1);
        total.value = fetched.$2;
        history.assignAll(fetched.$3);
      },
      showsLoading: !isQuiet && !hasData,
      keepsStateOnFailure: hasData,
      isStale: () => _loads.isStale(ticket),
    );
  }

  Future<void> refreshWallet(Currency currency) async {
    final fresh = await _wallets.getWallet(currency);
    final index = wallets.indexWhere((wallet) => wallet.currency == currency);
    if (index < 0) {
      wallets.add(fresh);
    } else {
      wallets[index] = fresh;
    }
  }

  Future<void> createAccount(Currency currency, {bool consent = false, String? type}) async {
    await _wallets.requestAccount(currency, consent: consent, type: type);
    await refreshWallet(currency);
  }
}
