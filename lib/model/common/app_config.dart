import 'package:zolan/model/common/payment_channel.dart';

class AppTimings {
  const AppTimings({
    required this.resendWindow,
    required this.lockTimeout,
    required this.externalLinkPause,
    required this.verificationPollInterval,
    required this.bannerAutoplay,
  });

  static const AppTimings fallback = AppTimings(
    resendWindow: Duration(seconds: 30),
    lockTimeout: Duration(seconds: 60),
    externalLinkPause: Duration(minutes: 2),
    verificationPollInterval: Duration(seconds: 5),
    bannerAutoplay: Duration(seconds: 5),
  );

  final Duration resendWindow;
  final Duration lockTimeout;
  final Duration externalLinkPause;
  final Duration verificationPollInterval;
  final Duration bannerAutoplay;
}

class UploadRules {
  const UploadRules({
    required this.acceptedExtensions,
    required this.documentMaxWidth,
    required this.photoMaxWidth,
    required this.imageQuality,
  });

  static const UploadRules fallback = UploadRules(
    acceptedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
    documentMaxWidth: 2048,
    photoMaxWidth: 1024,
    imageQuality: 85,
  );

  final List<String> acceptedExtensions;
  final double documentMaxWidth;
  final double photoMaxWidth;
  final int imageQuality;
}

class AppConfig {
  const AppConfig({
    required this.minSupportedVersion,
    required this.timings,
    required this.uploads,
    this.disabledChannels = const {},
    this.isConvertDisabled = false,
    this.isMaintenance = false,
    this.notice,
    this.updateUrl,
  });

  final String minSupportedVersion;
  final AppTimings timings;
  final UploadRules uploads;
  final Set<PaymentChannel> disabledChannels;
  final bool isConvertDisabled;
  final bool isMaintenance;
  final String? notice;
  final String? updateUrl;
}
