import 'dart:async';

import 'package:get/get.dart';

class ZlAutoAdvance {
  ZlAutoAdvance({this.interval = const Duration(seconds: 6)});

  final Duration interval;

  final RxInt ticks = 0.obs;

  Timer? _timer;
  Duration _pageDuration = Duration.zero;
  bool _isHeld = false;

  void start(Duration pageDuration) {
    _pageDuration = pageDuration;
    reschedule();
  }

  void stop() {
    _pageDuration = Duration.zero;
    _timer?.cancel();
  }

  void hold() {
    _isHeld = true;
    _timer?.cancel();
  }

  void release() {
    _isHeld = false;
    reschedule();
  }

  void reschedule() {
    _timer?.cancel();
    if (_isHeld || _pageDuration == Duration.zero) return;
    _timer = Timer(interval, () => ticks.value++);
  }

  void dispose() => _timer?.cancel();
}
