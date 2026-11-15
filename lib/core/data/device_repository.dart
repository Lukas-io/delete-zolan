import 'package:flutter/foundation.dart';
import 'package:zolan/core/copy/device_copy.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/trusted_device.dart';

abstract interface class DeviceRepository {
  Future<List<TrustedDevice>> list();

  Future<void> revoke(String id, String pin);

  Future<void> revokeOthers(String pin);
}

class MockDeviceRepository implements DeviceRepository {
  MockDeviceRepository(this._session) : _others = _seedOthers();

  static const String _newDeviceNotice =
      'This is a new device. Your account may apply extra checks on it for now.';

  final SessionRepository _session;
  final List<TrustedDevice> _others;
  int _failedPinAttempts = 0;

  static List<TrustedDevice> _seedOthers() {
    final now = DateTime.now();
    return [
      TrustedDevice(
        id: 'mock-device-1',
        name: 'iPhone 14',
        platform: DevicePlatform.ios,
        lastSeen: now.subtract(const Duration(hours: 3)),
      ),
      TrustedDevice(
        id: 'mock-device-2',
        name: 'Pixel 7',
        platform: DevicePlatform.android,
        lastSeen: now.subtract(const Duration(days: 6)),
      ),
    ];
  }

  Future<TrustedDevice> _current() async => TrustedDevice(
    id: await ZlSecureStore.instance.loadDeviceId(),
    name: 'This phone',
    platform: defaultTargetPlatform == TargetPlatform.android
        ? DevicePlatform.android
        : DevicePlatform.ios,
    lastSeen: DateTime.now(),
    isCurrent: true,
    notice: MockSwitches.isNewDevice.value ? _newDeviceNotice : null,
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
      throw const ZlApiException(
        DeviceCopy.cannotRemoveCurrent,
        code: ZlErrorCode.validation,
      );
    }
    final before = _others.length;
    _others.removeWhere((device) => device.id == id);
    if (_others.length == before) {
      throw const ZlApiException(
        DeviceCopy.notFound,
        code: ZlErrorCode.validation,
      );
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
      throw const ZlApiException(
        DeviceCopy.pinLocked,
        code: ZlErrorCode.pinLocked,
      );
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
