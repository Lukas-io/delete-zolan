import 'package:get/get.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/security/zl_session_hub.dart';

class ZlPinLogin extends GetxService {
  ZlPinLogin(this._store, this._biometrics, ZlSessionHub hub) {
    hub.register(_teardownName, (_) => _reset());
  }

  static const String _teardownName = 'pinLogin';
  static const String _disabledKey = 'zl_pin_login_disabled';

  final ZlSecureStore _store;
  final ZlBiometrics _biometrics;

  final RxBool isEnabled = true.obs;

  Future<void>? _loading;

  Future<void> load() => _loading ??= _readEnabled();

  Future<bool> isRequired() async {
    await load();
    return isEnabled.value;
  }

  Future<void> enable() async {
    await load();
    isEnabled.value = true;
    await _store.delete(_disabledKey);
  }

  Future<void> disable() async {
    await load();
    isEnabled.value = false;
    await _biometrics.disable();
    await _store.write(_disabledKey, '1');
  }

  Future<void> _readEnabled() async {
    final stored = await _store.read(_disabledKey);
    isEnabled.value = (stored ?? '').isEmpty;
  }

  Future<void> _reset() async {
    isEnabled.value = true;
    await _store.delete(_disabledKey);
  }
}
