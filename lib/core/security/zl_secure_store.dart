import 'dart:async';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zolan/core/log/zl_log.dart';

abstract interface class ZlTokenStore {
  String? get accessToken;
  bool get hasSession;
  Future<void> hydrate();
  Future<void> save({required String accessToken, required String refreshToken});
  Future<String?> readRefreshToken();
  Future<void> clear();
}

class ZlSecureStore implements ZlTokenStore {
  ZlSecureStore({FlutterSecureStorage? secure, GetStorage? box})
    : _secure = secure ?? _defaultSecure,
      _box = box ?? GetStorage();

  static final ZlSecureStore instance = ZlSecureStore();

  static const FlutterSecureStorage _defaultSecure = FlutterSecureStorage(
    aOptions: AndroidOptions(
      resetOnError: true,
      migrateOnAlgorithmChange: true,
      keyCipherAlgorithm: KeyCipherAlgorithm.RSA_ECB_OAEPwithSHA_256andMGF1Padding,
      storageCipherAlgorithm: StorageCipherAlgorithm.AES_GCM_NoPadding,
    ),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.unlocked_this_device, synchronizable: false),
  );

  static const String accessKey = 'zl_access_token';
  static const String refreshKey = 'zl_refresh_token';
  static const String deviceIdKey = 'zl_device_id';
  static const String _installMarkerKey = 'zl_secure_install_marker';
  static const List<String> _userScopedKeys = [accessKey, refreshKey];

  final FlutterSecureStorage _secure;
  final GetStorage _box;

  String? _access;
  String? _deviceId;
  bool _hydrated = false;
  bool _readsBlocked = false;
  Future<void> _writes = Future<void>.value();

  @override
  String? get accessToken => _access;

  @override
  bool get hasSession => (_access ?? '').isNotEmpty;

  String get deviceId => _deviceId ?? '';

  @override
  Future<void> hydrate() async {
    if (_hydrated) return;
    if (_box.read(_installMarkerKey) == null) {
      final didWipe = await _discardItemsFromPreviousInstall();
      if (didWipe) await _box.write(_installMarkerKey, '1');
    }
    _access = await read(accessKey);
    await loadDeviceId();
    _hydrated = true;
  }

  Future<String> loadDeviceId() async {
    final cached = _deviceId;
    if (cached != null) return cached;
    final stored = await read(deviceIdKey);
    final id = (stored ?? '').isNotEmpty ? stored! : _newDeviceId();
    _deviceId = id;
    if (stored != id) await write(deviceIdKey, id);
    return id;
  }

  @override
  Future<void> save({required String accessToken, required String refreshToken}) {
    _access = accessToken;
    _readsBlocked = false;
    return _enqueue(() async {
      await _write(accessKey, accessToken);
      await _write(refreshKey, refreshToken);
    });
  }

  @override
  Future<String?> readRefreshToken() => read(refreshKey);

  @override
  Future<void> clear() {
    _access = null;
    return _enqueue(() async {
      for (final key in _userScopedKeys) {
        await _delete(key);
      }
    });
  }

  Future<void> wipe() {
    _access = null;
    _deviceId = null;
    return _enqueue(() async {
      try {
        await _secure.deleteAll();
      } catch (error, stack) {
        ZlLog.warn('secure_store.wipe_failed', {'type': error.runtimeType.toString()});
        ZlLog.error(error, stack);
      }
    });
  }

  Future<String?> read(String key) async {
    await _writes;
    if (_readsBlocked) return null;
    try {
      return await _secure.read(key: key);
    } catch (error) {
      ZlLog.warn('secure_store.read_failed', {'key': key, 'type': error.runtimeType.toString()});
      return null;
    }
  }

  Future<void> write(String key, String value) => _enqueue(() => _write(key, value));

  Future<void> delete(String key) => _enqueue(() => _delete(key));

  Future<bool> _discardItemsFromPreviousInstall() async {
    _access = null;
    try {
      await _secure.deleteAll();
      return true;
    } catch (error) {
      _readsBlocked = true;
      ZlLog.warn('secure_store.reinstall_wipe_failed', {'type': error.runtimeType.toString()});
      return false;
    }
  }

  static String _newDeviceId() {
    final random = Random.secure();
    return List<String>.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  }

  Future<void> _enqueue(Future<void> Function() job) => _writes = _writes.then((_) => job());

  Future<void> _write(String key, String value) async {
    try {
      await _secure.write(key: key, value: value);
    } catch (error) {
      ZlLog.warn('secure_store.write_failed', {'key': key, 'type': error.runtimeType.toString()});
    }
  }

  Future<void> _delete(String key) async {
    try {
      await _secure.delete(key: key);
    } catch (error) {
      ZlLog.warn('secure_store.delete_failed', {'key': key, 'type': error.runtimeType.toString()});
    }
  }
}
