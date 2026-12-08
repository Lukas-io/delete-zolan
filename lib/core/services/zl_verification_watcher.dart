import 'dart:async';

import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/services/zl_remote_config.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/business/kyb_state.dart';

class ZlVerificationWatcher<T> {
  ZlVerificationWatcher(this._fetch, this._isPending);

  // TODO(api): GAPS BZ5 the server should push the verification status instead of the app polling
  static ZlVerificationWatcher<KycState> kyc(UserRepository users) {
    return ZlVerificationWatcher<KycState>(users.getKyc, (state) => state.isInReview);
  }

  static ZlVerificationWatcher<KybState> kyb(BusinessRepository business) {
    return ZlVerificationWatcher<KybState>(business.getKyb, (state) => state.status == KybStatus.inReview);
  }

  final Future<T> Function() _fetch;
  final bool Function(T state) _isPending;

  Timer? _timer;
  bool _isChecking = false;

  bool get isRunning => _timer != null;

  void start(void Function(T state) onState) {
    if (isRunning) return;
    _timer = Timer.periodic(ZlRemoteConfig.to.timings.verificationPollInterval, (_) => _check(onState));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _check(void Function(T state) onState) async {
    if (_isChecking) return;
    _isChecking = true;
    try {
      final state = await _fetch();
      if (!isRunning) return;
      if (!_isPending(state)) stop();
      onState(state);
    } on Object {
      return;
    } finally {
      _isChecking = false;
    }
  }
}
