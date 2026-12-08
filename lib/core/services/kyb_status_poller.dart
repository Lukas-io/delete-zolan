import 'dart:async';

import 'package:zolan/core/data/business_repository.dart';
import 'package:zolan/model/business/kyb_state.dart';

class KybStatusPoller {
  KybStatusPoller(this._repository);

  static const Duration interval = Duration(seconds: 3);

  final BusinessRepository _repository;

  Timer? _timer;
  bool _isChecking = false;

  bool get isRunning => _timer != null;

  void start(void Function(KybState state) onState) {
    stop();
    // TODO(api): GAPS BZ5 the server should push the verified status instead of the app polling
    _timer = Timer.periodic(interval, (_) => _check(onState));
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _check(void Function(KybState state) onState) async {
    if (_isChecking) return;
    _isChecking = true;
    try {
      final state = await _repository.getKyb();
      if (_timer == null) return;
      onState(state);
      if (state.status != KybStatus.inReview) stop();
    } on Object {
      return;
    } finally {
      _isChecking = false;
    }
  }
}
