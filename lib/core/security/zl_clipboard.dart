import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/log/zl_log.dart';
import 'package:zolan/design/motion/zl_haptics.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

abstract final class ZlClipboard {
  static const MethodChannel _channel = MethodChannel('zolan/clipboard');
  static const Duration lifetime = Duration(seconds: 60);

  static Future<bool> copySensitive(String value) async {
    try {
      await _channel.invokeMethod<void>('copySensitive', {'value': value, 'lifetimeSeconds': lifetime.inSeconds});
    } on PlatformException catch (error) {
      ZlLog.warn('clipboard.copy_failed', {'platformCode': error.code});
      return false;
    } on MissingPluginException {
      ZlLog.warn('clipboard.channel_missing');
      return false;
    }
    if (kDebugMode) ZlLog.debug('clipboard.copied', await debugReadout() ?? const {});
    return true;
  }

  static Future<void> copyWithFeedback(String label, String value, {String? toast}) async {
    final isCopied = await copySensitive(value);
    if (isCopied) {
      ZlHaptics.success();
      ZlToast.success(toast ?? ZlL10n.strings.walletCopied(label));
    } else {
      ZlToast.error(ZlL10n.strings.securityCopyFailed);
    }
  }

  static Future<void> clearIfOurs() async {
    try {
      await _channel.invokeMethod<void>('clearIfOurs');
    } on PlatformException catch (error) {
      ZlLog.warn('clipboard.clear_failed', {'platformCode': error.code});
    } on MissingPluginException {
      ZlLog.warn('clipboard.channel_missing');
    }
  }

  static Future<Map<String, Object?>?> debugReadout() async {
    if (!kDebugMode) return null;
    try {
      final readout = await _channel.invokeMapMethod<String, Object?>('debugReadout');
      return readout;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
