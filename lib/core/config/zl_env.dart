import 'package:flutter/foundation.dart';

abstract final class ZlEnv {
  static const String name = String.fromEnvironment('APP_ENV');
  static const String _baseUrl = String.fromEnvironment('BASE_URL');
  static const String _pins = String.fromEnvironment('PINS');
  static const bool _useMocks = bool.fromEnvironment('USE_MOCKS', defaultValue: !kReleaseMode);
  static const String _devApiRoot = 'https://api.dev.zolan.invalid';
  static const String _placeholderMarker = 'replace-with';

  static bool get isDev => name == 'dev';

  static bool get usesMocks => !kReleaseMode && _useMocks;

  static Uri get apiRoot => Uri.parse(_trimmed(_baseUrl.isEmpty ? _devApiRoot : _baseUrl));

  static List<String> get pinnedSpkiHashes =>
      _pins.split(',').map((pin) => pin.trim()).where((pin) => pin.isNotEmpty).toList(growable: false);

  static const bool hasLiveDataLayer = false;

  static bool get isMissingLiveConfig => kReleaseMode && (_useMocks || !_hasLiveBaseUrl || !hasLiveDataLayer);

  static bool get _hasLiveBaseUrl {
    final url = _baseUrl.trim();
    if (url.isEmpty || url.contains(_placeholderMarker)) return false;
    final uri = Uri.tryParse(url);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }

  static String _trimmed(String url) {
    var value = url.trim();
    while (value.endsWith('/')) {
      value = value.substring(0, value.length - 1);
    }
    return value;
  }
}
