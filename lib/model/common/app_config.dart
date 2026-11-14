import 'package:zolan/model/common/payment_channel.dart';

class AppConfig {
  const AppConfig({
    required this.minSupportedVersion,
    this.disabledChannels = const {},
    this.isConvertDisabled = false,
    this.isMaintenance = false,
    this.notice,
    this.updateUrl,
  });

  final String minSupportedVersion;
  final Set<PaymentChannel> disabledChannels;
  final bool isConvertDisabled;
  final bool isMaintenance;
  final String? notice;
  final String? updateUrl;
}
