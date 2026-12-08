import 'package:get/get.dart';
import 'package:zolan/core/services/zl_stale_guard.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';

class ZlAccountNameLookup {
  static const Duration typingPause = Duration(milliseconds: 350);

  final ZlStaleGuard _guard = ZlStaleGuard();

  final RxBool isResolving = false.obs;
  final RxnString error = RxnString();

  void schedule({
    required bool isReady,
    required Future<String> Function() resolve,
    required void Function(String name) onResolved,
  }) {
    _guard.cancel();
    error.value = null;
    isResolving.value = isReady;
    if (isReady) _guard.debounce(typingPause, () => _run(resolve, onResolved));
  }

  void cancel() {
    _guard.cancel();
    isResolving.value = false;
  }

  Future<void> _run(Future<String> Function() resolve, void Function(String name) onResolved) async {
    final ticket = _guard.begin();
    try {
      final name = await resolve();
      if (_guard.isStale(ticket)) return;
      onResolved(name);
    } on ZlApiException catch (failure) {
      if (_guard.isStale(ticket)) return;
      error.value = failure.message;
    } on Object {
      if (_guard.isStale(ticket)) return;
      error.value = ZlL10n.strings.commonSomethingWentWrong;
    }
    isResolving.value = false;
  }

  void dispose() => _guard.cancel();
}
