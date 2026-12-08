import 'package:get/get.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/model/auth/pin_policy.dart';

class ZlPinRules extends GetxService {
  ZlPinRules(this._repository);

  final SessionRepository _repository;

  PinPolicy? _policy;

  static ZlPinRules get to => Get.find<ZlPinRules>();

  int get length => _policy!.length;

  Future<void> load() async {
    if (_policy != null) return;
    _policy = await _repository.getPinPolicy();
  }
}
