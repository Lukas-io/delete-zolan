import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/validation/zl_nin.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/common/load_state.dart';

// TODO(rebuild): 0b part 2, live only while the verification flow is open
class KycController extends GetxController {
  KycController(this._users);

  static const Duration watchInterval = Duration(seconds: 3);

  final UserRepository _users;

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rx<KycState> kyc = const KycState(tier: KycTier.none, status: KycStatus.notSubmitted).obs;
  final RxString nin = ''.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString error = RxnString();

  Timer? _watch;
  bool _isClosed = false;

  bool get canSubmit => ZlNin.validate(nin.value).isValid && !isSubmitting.value;

  void setNin(String value) => nin.value = value;

  Future<void> load() async {
    state.value = LoadState.loading;
    try {
      _apply(await _users.getKyc());
      state.value = LoadState.loaded;
    } catch (_) {
      state.value = LoadState.failed;
    }
  }

  Future<void> submit() async {
    if (!canSubmit) return;
    isSubmitting.value = true;
    error.value = null;
    try {
      // TODO(design): consent line for the tier 1 NIN check
      final started = await _users.startKyc(nin: nin.value, consentGranted: true);
      final reference = started.referenceId;
      if (reference == null) {
        _apply(started);
        return;
      }
      // TODO(design): the provider widget opens here between starting and completing the session
      _apply(await _users.completeKyc(reference));
    } on ZlApiException catch (failure) {
      error.value = failure.message;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _apply(KycState next) {
    kyc.value = next;
    _watch?.cancel();
    if (next.isInReview && !_isClosed) _watch = Timer(watchInterval, _poll);
  }

  Future<void> _poll() async {
    try {
      _apply(await _users.getKyc());
    } catch (_) {
      return;
    }
  }

  @override
  void onClose() {
    _isClosed = true;
    _watch?.cancel();
    super.onClose();
  }
}
