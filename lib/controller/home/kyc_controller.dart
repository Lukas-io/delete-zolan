import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/common/load_state.dart';

class KycController extends GetxController with ZlLoads {
  KycController(this._users, this._session);

  static const Duration watchInterval = Duration(seconds: 3);

  final UserRepository _users;
  final SessionController _session;
  final ZlStaleGuard _watch = ZlStaleGuard();

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rx<KycState> kyc = const KycState(tier: KycTier.none, status: KycStatus.notSubmitted).obs;

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() => trackLoad(state, _users.getKyc, apply: _apply);

  void _apply(KycState next) {
    kyc.value = next;
    _session.updateKyc(next);
    _watch.cancel();
    if (next.isInReview) _watch.debounce(watchInterval, _poll);
  }

  Future<void> _poll() async {
    final ticket = _watch.begin();
    try {
      final next = await _users.getKyc();
      if (!_watch.isStale(ticket)) _apply(next);
    } on Object catch (failure) {
      loadError.value = failure.toString();
    }
  }

  @override
  void onClose() {
    _watch.cancel();
    super.onClose();
  }
}
