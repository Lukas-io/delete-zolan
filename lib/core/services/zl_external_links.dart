import 'package:url_launcher/url_launcher.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/design/widgets/zl_toast.dart';

abstract final class ZlExternalLinks {
  static Future<bool> open(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return _fail();
    return openUri(uri);
  }

  static Future<bool> openUri(Uri uri) {
    if (!_isAllowed(uri)) return _fail();
    return _launch(uri);
  }

  static Future<bool> mail(String address) => _launch(Uri(scheme: 'mailto', path: address));

  static Future<bool> call(String phone) => _launch(Uri(scheme: 'tel', path: phone));

  static bool _isAllowed(Uri uri) => switch (uri.scheme) {
    'https' => uri.host.isNotEmpty,
    'mailto' || 'tel' => true,
    _ => false,
  };

  static Future<bool> _launch(Uri uri) async {
    ZlAppLock.pauseFor(ZlLockPolicy.externalLinkPause);
    final isOpened = await _tryLaunch(uri);
    if (!isOpened) {
      ZlAppLock.endPause();
      ZlToast.error(ZlL10n.strings.commonLinkUnavailable);
    }
    return isOpened;
  }

  static Future<bool> _tryLaunch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  static Future<bool> _fail() async {
    ZlToast.error(ZlL10n.strings.commonLinkUnavailable);
    return false;
  }
}
