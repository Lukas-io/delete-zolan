import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/model/common/crypto_network.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/wallet/wallet.dart';

class WalletController extends GetxController {
  WalletController(this._wallets, this._transactions);

  static const int historyLimit = 200;

  final WalletRepository _wallets;
  final TransactionRepository _transactions;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<Wallet> wallets = <Wallet>[].obs;
  final RxList<TransactionRecord> history = <TransactionRecord>[].obs;
  // TODO(rebuild): phase 0b, wallets load in both HomeController and WalletController
  final RxBool isBalanceHidden = false.obs;

  StreamSubscription<void>? _changes;

  @override
  void onInit() {
    super.onInit();
    _changes = _wallets.changes.listen((_) => load(isQuiet: true));
  }

  @override
  void onClose() {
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

  void toggleBalance() => isBalanceHidden.value = !isBalanceHidden.value;

  Future<void> load({bool isQuiet = false}) async {
    if (!isQuiet && wallets.isEmpty) state.value = LoadState.loading;
    try {
      final fetched = await _wallets.getWallets();
      final records = await _transactions.getTransactions(limit: historyLimit);
      wallets.assignAll(fetched);
      history.assignAll(records);
      state.value = LoadState.loaded;
    } catch (_) {
      if (wallets.isEmpty) state.value = LoadState.failed;
    }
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

  Future<void> createAccount(Currency currency, {bool consent = false, CryptoNetwork? network}) async {
    await _wallets.requestAccount(currency, consent: consent, network: network);
    await refreshWallet(currency);
  }
}
