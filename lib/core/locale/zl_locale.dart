import 'dart:ui';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

enum ZlLocaleMode { device, fixed }

abstract final class ZlLocale {
  static const ZlLocaleMode mode = ZlLocaleMode.device;

  static const String fixedTag = 'en_US';

  static String get tag => switch (mode) {
    ZlLocaleMode.device => _deviceTag,
    ZlLocaleMode.fixed => fixedTag,
  };

  static Future<void> load() async {
    if (mode == ZlLocaleMode.device) await initializeDateFormatting();
  }

  static bool get isEnglish => tag.startsWith('en');

  static String get _deviceTag {
    final device = PlatformDispatcher.instance.locale.toString();
    return Intl.verifiedLocale(device, DateFormat.localeExists, onFailure: (_) => fixedTag) ?? fixedTag;
  }
}
