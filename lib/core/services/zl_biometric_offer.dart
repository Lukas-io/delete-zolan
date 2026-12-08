import 'package:get/get.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/core/security/zl_secure_store.dart';

class ZlBiometricOffer extends GetxService {
  ZlBiometricOffer(this._store, this._biometrics);

  static const String _offeredKey = 'zl_biometric_offered';

  final ZlSecureStore _store;
  final ZlBiometrics _biometrics;

  String get methodLabel => _biometrics.kind.value.label;

  Future<bool> isDue() async {
    if (!ZlLockPolicy.offersBiometricAfterSignIn) return false;
    await _biometrics.load();
    if (_biometrics.isEnabled.value) return false;
    if ((await _store.read(_offeredKey) ?? '').isNotEmpty) return false;
    return _biometrics.isAvailable();
  }

  Future<void> markOffered() => _store.write(_offeredKey, '1');

  Future<bool> accept() => _biometrics.enable();
}
