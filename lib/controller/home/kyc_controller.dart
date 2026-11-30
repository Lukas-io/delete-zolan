import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/common/load_state.dart';

class KycController extends GetxController {
  KycController(this._users);

  static const String thirdPartyDocumentType = 'BVN';
  // TODO(api): hard-coded BVN, the KYC questionnaire sends the real document
  static const String thirdPartyIdNumber = '22134098761';
  static const Duration watchInterval = Duration(seconds: 3);

  final UserRepository _users;

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rx<KycStatus> status = KycStatus.unverified.obs;
  final RxBool isSubmitting = false.obs;
  final RxnString error = RxnString();

  Timer? _watch;
  bool _isClosed = false;

  Future<void> load() async {
    state.value = LoadState.loading;
    try {
      _apply(await _users.getKycStatus());
      state.value = LoadState.loaded;
    } catch (_) {
      state.value = LoadState.failed;
    }
  }

  Future<void> submit() async {
    if (isSubmitting.value) return;
    isSubmitting.value = true;
    error.value = null;
    try {
      _apply(await _users.submitKyc(documentType: thirdPartyDocumentType, idNumber: thirdPartyIdNumber));
    } on ZlApiException catch (failure) {
      error.value = failure.message;
    } finally {
      isSubmitting.value = false;
    }
  }

  void _apply(KycStatus next) {
    status.value = next;
    _watch?.cancel();
    // TODO(api): the mock auto-verifies after a delay, the server decides the KYC tier
    if (next == KycStatus.pending && !_isClosed) _watch = Timer(watchInterval, _poll);
  }

  Future<void> _poll() async {
    try {
      _apply(await _users.getKycStatus());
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
