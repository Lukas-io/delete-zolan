import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/security/zl_user_scope.dart';
import 'package:zolan/core/services/kyb_status_poller.dart';
import 'package:zolan/model/business/kyb_state.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/common/load_state.dart';

class HomeController extends GetxController with ZlLoads {
  HomeController(
    this._walletRepository,
    this._wallets,
    this._transactions,
    this._users,
    this._business,
    this._session,
  );

  static const Duration kycWatchInterval = Duration(seconds: 4);

  static const String _scopeName = 'home';

  static const KycState _unverified = KycState(tier: KycTier.none, status: KycStatus.notSubmitted);

  final WalletRepository _walletRepository;
  final WalletController _wallets;
  final TransactionRepository _transactions;
  final UserRepository _users;
  final BusinessRepository _business;
  final SessionController _session;
  final ZlStaleGuard _unreadLoads = ZlStaleGuard();
  final ZlStaleGuard _kycWatch = ZlStaleGuard();
  final StreamController<void> _kybVerified = StreamController<void>.broadcast();
  late final KybStatusPoller _kybPoller = KybStatusPoller(_business);

  final Rx<LoadState> unreadState = LoadState.idle.obs;
  final RxInt unreadCount = 0.obs;
  final RxString businessName = ''.obs;

  bool _hasOfferedFirstDeposit = false;

  StreamSubscription<void>? _changes;
  Worker? _userWatch;
  bool _wasInReview = false;

  KycState get kyc => _session.user.value?.kyc ?? _unverified;

  Stream<void> get kybVerified => _kybVerified.stream;

  bool get isVerified => kyc.canMoveMoney;

  bool get showsVerifyCard => _session.isBusiness ? !kyc.canMoveMoney : !kyc.isComplete;

  String get greetingName {
    final user = _session.user.value;
    if (user == null) return '';
    return user.isBusiness ? businessName.value : user.firstName;
  }

  LoadState get phase {
    final wallets = _wallets.state.value;
    final unread = unreadState.value;
    if (wallets == LoadState.loaded && unread == LoadState.loaded) return LoadState.loaded;
    if (wallets == LoadState.failed || unread == LoadState.failed) return LoadState.failed;
    return LoadState.loading;
  }

  @override
  void onInit() {
    super.onInit();
    _changes = _walletRepository.changes.listen((_) => _loadUnread(isQuiet: true));
    _userWatch = ever(_session.user, _onUserChanged);
    ZlUserScope.register(_scopeName, reset);
    _watchKyc();
  }

  Future<void> reload() async {
    await Future.wait([
      _wallets.load(isQuiet: true),
      _loadUnread(isQuiet: unreadState.value == LoadState.loaded),
      _refreshProfile(),
      _loadBusinessName(),
    ]);
  }

  Future<bool> takeFirstDepositOffer() async {
    if (_hasOfferedFirstDeposit || !isVerified) return false;
    try {
      final isFree = await _walletRepository.isFirstDepositFree();
      _hasOfferedFirstDeposit = isFree;
      return isFree;
    } on Object {
      return false;
    }
  }

  void reset() {
    _hasOfferedFirstDeposit = false;
    _unreadLoads.cancel();
    _kycWatch.cancel();
    _kybPoller.stop();
    _wasInReview = false;
    businessName.value = '';
    unreadCount.value = 0;
    unreadState.value = LoadState.idle;
  }

  Future<void> _loadUnread({bool isQuiet = false}) {
    final ticket = _unreadLoads.begin();
    final hasData = unreadState.value == LoadState.loaded;
    return trackLoad(
      unreadState,
      _transactions.unreadNotificationCount,
      apply: (count) => unreadCount.value = count,
      showsLoading: !isQuiet && !hasData,
      keepsStateOnFailure: hasData,
      isStale: () => _unreadLoads.isStale(ticket),
    );
  }

  Future<void> _refreshProfile() async {
    try {
      _session.updateUser(await _users.getProfile());
    } on Object catch (error) {
      loadError.value = error.toString();
    }
  }

  Future<void> _loadBusinessName() async {
    if (!_session.isBusiness) return;
    // TODO(api): GAPS BZ20 business name and KYB status on the signed in user
    try {
      businessName.value = (await _business.getProfile()).businessName;
    } on Object catch (error) {
      loadError.value = error.toString();
    }
  }

  void _onUserChanged(UserProfile? user) {
    _watchKyc();
    _reloadWalletsWhenBusinessVerified(user);
  }

  void _reloadWalletsWhenBusinessVerified(UserProfile? user) {
    final wasInReview = _wasInReview;
    _wasInReview = user?.kyc.isInReview ?? false;
    final isVerified = user?.canMoveMoney ?? false;
    if (!wasInReview || !isVerified || user?.isBusiness != true) return;
    _wallets.load(isQuiet: true);
    _kybVerified.add(null);
  }

  void _watchKyc() {
    _kycWatch.cancel();
    if (!kyc.isInReview) return _kybPoller.stop();
    if (_session.isBusiness) return _watchKyb();
    _kycWatch.debounce(kycWatchInterval, _refreshKyc);
  }

  void _watchKyb() {
    if (!_kybPoller.isRunning) _kybPoller.start(_onKybState);
  }

  void _onKybState(KybState state) {
    if (state.status == KybStatus.verified) _refreshProfile();
  }

  Future<void> _refreshKyc() async {
    final ticket = _kycWatch.begin();
    try {
      final next = await _users.getKyc();
      if (_kycWatch.isStale(ticket)) return;
      _session.updateKyc(next);
    } on Object catch (error) {
      loadError.value = error.toString();
    }
  }

  @override
  void onClose() {
    ZlUserScope.unregister(_scopeName);
    _unreadLoads.cancel();
    _kycWatch.cancel();
    _kybPoller.stop();
    unawaited(_kybVerified.close());
    _userWatch?.dispose();
    _changes?.cancel();
    super.onClose();
  }
}
