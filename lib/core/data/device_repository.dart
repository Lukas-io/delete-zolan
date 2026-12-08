import 'package:zolan/model/account/trusted_device.dart';

abstract interface class DeviceRepository {
  Future<List<TrustedDevice>> list();

  Future<void> revoke(String id, String pin);

  Future<void> revokeOthers(String pin);
}
