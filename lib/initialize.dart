import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/router/modules.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/security/zl_secure_window.dart';
import 'package:zolan/core/security/zl_temp_files.dart';
import 'package:zolan/model/common/currency.dart';

Future<void> initializeZolan() async {
  LicenseRegistry.addLicense(_fontLicenses);
  await GetStorage.init();
  await ZlSecureStore.instance.hydrate();
  await ZlSecureWindow.protectApp();
  await ZlTempFiles.purge();
  for (final module in zolanModules) {
    module.bind();
  }
  CurrencyDirectory.load(await Get.find<WalletRepository>().getCurrencies());
}

Stream<LicenseEntry> _fontLicenses() async* {
  final text = await rootBundle.loadString('assets/fonts/CabinetGrotesk-FFL.txt');
  yield LicenseEntryWithLineBreaks(['Cabinet Grotesk'], text);
}
