import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/security/zl_clipboard.dart';

class ZlTwoFactorKey {
  static const Duration confirmationWindow = Duration(seconds: 2);

  final RxBool isCopied = false.obs;

  Timer? _reset;

  Future<bool> copy(String key) async {
    final isDone = await ZlClipboard.copySensitive(key);
    if (!isDone) return false;
    isCopied.value = true;
    _reset?.cancel();
    _reset = Timer(confirmationWindow, () => isCopied.value = false);
    return true;
  }

  void dispose() => _reset?.cancel();
}
