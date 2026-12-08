import 'package:get/get.dart';
import 'package:zolan/core/services/zl_remote_config.dart';

class ZlResendCountdown {
  final Rxn<DateTime> until = Rxn<DateTime>();

  bool get isActive => until.value?.isAfter(DateTime.now()) ?? false;

  void start() => until.value = DateTime.now().add(ZlRemoteConfig.to.timings.resendWindow);

  void clear() => until.value = null;
}
