import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/core/services/zl_verification_watcher.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/account/kyc_flags.dart';

class KycController extends GetxController with ZlLoads {
  KycController(this._users, this._session);

  final UserRepository _users;
  final SessionController _session;
  late final ZlVerificationWatcher<KycState> _watcher = ZlVerificationWatcher.kyc(_users);

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rx<KycState> kyc = const KycState(
    tier: KycTier.none,
    status: KycStatus.notSubmitted,
    flags: KycFlags.none(),
  ).obs;

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() => trackLoad(state, _users.getKyc, apply: _apply);

  void _apply(KycState next) {
    kyc.value = next;
    _session.updateKyc(next);
    if (next.isInReview) _watcher.start(_apply);
  }

  @override
  void onClose() {
    _watcher.stop();
    super.onClose();
  }
}
