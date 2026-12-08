import 'package:zolan/model/common/app_config.dart';
import 'package:zolan/model/common/zl_country.dart';

abstract final class MockConfig {
  static const Duration latency = Duration(milliseconds: 250);
  static const String unsupportedVersion = '999.0.0';
  static const String supportedVersion = '0.0.0';
  static const String notice = 'Some payment partners are slower than usual today.';

  // TODO(api): GAPS S72 timings and upload rules are not served
  static const AppTimings timings = AppTimings(
    resendWindow: Duration(seconds: 30),
    lockTimeout: Duration(seconds: 60),
    externalLinkPause: Duration(minutes: 2),
    verificationPollInterval: Duration(seconds: 3),
    bannerAutoplay: Duration(seconds: 5),
  );

  static const UploadRules uploads = UploadRules(
    acceptedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    documentMaxWidth: 2048,
    photoMaxWidth: 1024,
    imageQuality: 85,
  );

  // TODO(api): GAPS S92 support contact links are not served
  static const SupportContacts support = SupportContacts(
    phoneUrl: 'tel:+2348144237401',
    emailUrl: 'mailto:support@zolan.com',
    whatsappUrl: 'https://wa.me/2348144237401',
    facebookUrl: 'https://facebook.com/zolan',
    instagramUrl: 'https://instagram.com/zolan',
    xUrl: 'https://x.com/zolan',
  );

  static String get defaultDial {
    return countries.countries.firstWhere((country) => country.code == countries.defaultCountryCode).dial;
  }

  static const ZlCountryCatalog countries = ZlCountryCatalog(
    defaultCountryCode: 'NG',
    countries: [
      ZlCountry(
        code: 'NG',
        name: 'Nigeria',
        dial: '+234',
        flagAsset: 'assets/flags/ngn.svg',
        phoneLength: 10,
        phoneGroups: [3, 3, 4],
      ),
      ZlCountry(
        code: 'GH',
        name: 'Ghana',
        dial: '+233',
        flagAsset: 'assets/flags/ghs.svg',
        phoneLength: 9,
        phoneGroups: [2, 3, 4],
      ),
      ZlCountry(
        code: 'ZA',
        name: 'South Africa',
        dial: '+27',
        flagAsset: 'assets/flags/zar.svg',
        phoneLength: 9,
        phoneGroups: [2, 3, 4],
      ),
      ZlCountry(
        code: 'KE',
        name: 'Kenya',
        dial: '+254',
        flagAsset: 'assets/flags/kes.svg',
        phoneLength: 9,
        phoneGroups: [3, 3, 3],
      ),
      ZlCountry(
        code: 'US',
        name: 'United States of America',
        dial: '+1',
        flagAsset: 'assets/flags/usd.svg',
        phoneLength: 10,
        phoneGroups: [3, 3, 4],
      ),
      ZlCountry(
        code: 'CN',
        name: 'China',
        dial: '+86',
        flagAsset: 'assets/flags/cny.svg',
        phoneLength: 11,
        phoneGroups: [3, 4, 4],
      ),
    ],
  );
}
