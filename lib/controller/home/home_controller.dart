import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/model/wallet/wallet.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/home/home_snapshot.dart';

class HomeController extends GetxController {
  HomeController(this._wallets, this._transactions, this._users);

  static const int recentCount = 5;
  static const Duration kycWatchInterval = Duration(seconds: 4);

  final WalletRepository _wallets;
  final TransactionRepository _transactions;
  final UserRepository _users;

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rxn<HomeSnapshot> snapshot = Rxn<HomeSnapshot>();
  final Rx<KycState> kyc = const KycState(tier: KycTier.none, status: KycStatus.notSubmitted).obs;
  final RxString firstName = ''.obs;
  // TODO(rebuild): phase 0b, one balance visibility preference shared with WalletController
  final RxBool isBalanceHidden = false.obs;

  Timer? _kycWatch;
  StreamSubscription<void>? _changes;
  int _generation = 0;
  bool _isClosed = false;

  @override
  void onInit() {
    super.onInit();
    _changes = _wallets.changes.listen((_) => reload());
  }

  bool get isVerified => kyc.value.canMoveMoney;

  Future<void> load({bool force = false}) async {
    if (state.value == LoadState.loading) return;
    if (!force && state.value == LoadState.loaded) return;
    final hasValue = snapshot.value != null;
    if (!hasValue) state.value = LoadState.loading;
    final generation = ++_generation;
    try {
      final (total, wallets, recent, unread, profile) = await (
        _wallets.getTotalBalanceUsd(),
        _wallets.getWallets(),
        _transactions.getRecent(count: recentCount),
        _transactions.unreadNotificationCount(),
        _users.getProfile(),
      ).wait;
      if (_isClosed || generation != _generation) return;
      snapshot.value = HomeSnapshot(total: total, wallets: Wallet.ranked(wallets), recent: recent, unreadCount: unread);
      firstName.value = profile.firstName;
      _applyKyc(profile.kyc);
      state.value = LoadState.loaded;
    } catch (_) {
      if (_isClosed || generation != _generation) return;
      if (!hasValue) state.value = LoadState.failed;
    }
  }

  Future<void> reload() => load(force: true);

  void toggleBalance() => isBalanceHidden.toggle();

  Future<void> refreshKyc() async {
    try {
      _applyKyc(await _users.getKyc());
    } catch (_) {
      return;
    }
  }

  void _applyKyc(KycState next) {
    kyc.value = next;
    _kycWatch?.cancel();
    if (next.isInReview && !_isClosed) {
      _kycWatch = Timer(kycWatchInterval, refreshKyc);
    }
  }

  @override
  void onClose() {
    _isClosed = true;
    _kycWatch?.cancel();
    _changes?.cancel();
    super.onClose();
  }
}
