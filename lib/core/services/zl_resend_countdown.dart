import 'package:get/get.dart';

class ZlResendCountdown {
  static const Duration window = Duration(seconds: 30);

  final Rxn<DateTime> until = Rxn<DateTime>();

  bool get isActive => until.value?.isAfter(DateTime.now()) ?? false;

  void start() => until.value = DateTime.now().add(window);

  void clear() => until.value = null;
}
