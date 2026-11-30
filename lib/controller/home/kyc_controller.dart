import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/validation/zl_nin.dart';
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
  final RxString nin = ''.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString error = RxnString();

  bool get canSubmit => ZlNin.validate(nin.value).isValid && !isSubmitting.value;

  void setNin(String value) => nin.value = value;

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() => trackLoad(state, _users.getKyc, apply: _apply);

  Future<bool> submit() async {
    if (!canSubmit) return false;
    isSubmitting.value = true;
    error.value = null;
    try {
      // TODO(design): consent line for the tier 1 NIN check
      final started = await _users.startKyc(nin: nin.value, consentGranted: true);
      final reference = started.referenceId;
      if (reference == null) {
        _apply(started);
        return true;
      }
      // TODO(design): the provider widget opens here between starting and completing the session
      _apply(await _users.completeKyc(reference));
      return true;
    } on ZlApiException catch (failure) {
      error.value = failure.message;
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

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
