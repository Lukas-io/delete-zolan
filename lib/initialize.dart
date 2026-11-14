import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zolan/core/router/modules.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/security/zl_secure_window.dart';

Future<void> initializeZolan() async {
  LicenseRegistry.addLicense(_fontLicenses);
  await GetStorage.init();
  await ZlSecureStore.instance.hydrate();
  await ZlSecureWindow.protectApp();
  for (final module in zolanModules) {
    module.bind();
  }
}

Stream<LicenseEntry> _fontLicenses() async* {
  final text = await rootBundle.loadString('assets/fonts/CabinetGrotesk-FFL.txt');
  yield LicenseEntryWithLineBreaks(['Cabinet Grotesk'], text);
}
