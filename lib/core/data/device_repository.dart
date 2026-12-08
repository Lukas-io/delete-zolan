import 'package:flutter/foundation.dart';
import 'package:zolan/core/copy/device_copy.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/trusted_device.dart';
import 'package:zolan/core/data/mock_identity.dart';

abstract interface class DeviceRepository {
  Future<List<TrustedDevice>> list();

  Future<void> revoke(String id, String pin);

  Future<void> revokeOthers(String pin);
}

class MockDeviceRepository implements DeviceRepository {
  MockDeviceRepository(this._session) : _others = MockIdentity.otherDevices(DateTime.now());

  final SessionRepository _session;
  final List<TrustedDevice> _others;
  int _failedPinAttempts = 0;

  Future<TrustedDevice> _current() async => TrustedDevice(
    id: await ZlSecureStore.instance.loadDeviceId(),
    name: MockIdentity.currentDeviceName,
    platform: defaultTargetPlatform == TargetPlatform.android ? DevicePlatform.android : DevicePlatform.ios,
    lastSeen: DateTime.now(),
    isCurrent: true,
    notice: MockSwitches.isNewDevice.value ? MockIdentity.newDeviceNotice : null,
  );

  @override
  Future<List<TrustedDevice>> list() async {
    await MockLatency.wait(MockCall.list);
    return List<TrustedDevice>.unmodifiable([await _current(), ..._others]);
  }

  @override
  Future<void> revoke(String id, String pin) async {
    await MockLatency.wait(MockCall.action);
    await _requireValidPin(pin);
    if (id == ZlSecureStore.instance.deviceId) {
      throw const ZlApiException(DeviceCopy.cannotRemoveCurrent, code: ZlErrorCode.validation);
    }
    final before = _others.length;
    _others.removeWhere((device) => device.id == id);
    if (_others.length == before) {
      throw const ZlApiException(DeviceCopy.notFound, code: ZlErrorCode.validation);
    }
  }

  @override
  Future<void> revokeOthers(String pin) async {
    await MockLatency.wait(MockCall.action);
    await _requireValidPin(pin);
    _others.clear();
  }

  Future<void> _requireValidPin(String pin) async {
    if (_failedPinAttempts >= MockSwitches.pinLockAfter.value) {
      throw const ZlApiException(DeviceCopy.pinLocked, code: ZlErrorCode.pinLocked);
    }
    if (await _session.verifyPin(pin)) {
      _failedPinAttempts = 0;
      return;
    }
    _failedPinAttempts++;
    final isLocked = _failedPinAttempts >= MockSwitches.pinLockAfter.value;
    throw ZlApiException(
      isLocked ? DeviceCopy.pinLocked : DeviceCopy.pinIncorrect,
      code: isLocked ? ZlErrorCode.pinLocked : ZlErrorCode.pinIncorrect,
    );
  }
}
