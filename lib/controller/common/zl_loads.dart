import 'package:get/get.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/load_state.dart';

mixin ZlLoads on GetxController {
  final RxnString loadError = RxnString();

  Future<bool> trackLoad<T>(
    Rx<LoadState> state,
    Future<T> Function() fetch, {
    required void Function(T value) apply,
    bool showsLoading = true,
    bool keepsStateOnFailure = false,
    bool Function()? isStale,
  }) async {
    if (showsLoading) state.value = LoadState.loading;
    try {
      final value = await fetch();
      if (isStale?.call() ?? false) return false;
      apply(value);
      loadError.value = null;
      state.value = LoadState.loaded;
      return true;
    } on Object catch (error) {
      if (isStale?.call() ?? false) return false;
      loadError.value = error is ZlApiException ? error.message : error.toString();
      if (!keepsStateOnFailure) state.value = LoadState.failed;
      return false;
    }
  }
}
