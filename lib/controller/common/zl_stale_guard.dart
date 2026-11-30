import 'dart:async';

class ZlStaleGuard {
  Timer? _timer;
  int _ticket = 0;

  int begin() => ++_ticket;

  bool isStale(int ticket) => ticket != _ticket;

  void debounce(Duration pause, void Function() action) {
    _timer?.cancel();
    _timer = Timer(pause, action);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
    _ticket++;
  }
}
