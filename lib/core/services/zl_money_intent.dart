import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/log/zl_log.dart';
import 'package:zolan/core/security/zl_secure_store.dart';
import 'package:zolan/model/transaction/transaction.dart';

enum ZlMoneyKind { transfer, conversion, withdrawal }

sealed class ZlMoneyOutcome {
  const ZlMoneyOutcome();
}

final class ZlMoneyApproved extends ZlMoneyOutcome {
  const ZlMoneyApproved(this.record);

  final TransactionRecord record;
}

final class ZlMoneyPending extends ZlMoneyOutcome {
  const ZlMoneyPending();
}

final class ZlMoneyRejected extends ZlMoneyOutcome {
  const ZlMoneyRejected(this.error);

  final ZlApiException error;
}

class _PendingMoney {
  const _PendingMoney({
    required this.key,
    required this.fingerprintHash,
    required this.kind,
    required this.startedAt,
    this.previewId,
  });

  factory _PendingMoney.fromJson(Map<String, dynamic> json) {
    return _PendingMoney(
      key: json['key'] as String,
      fingerprintHash: json['fingerprint'] as String,
      kind: ZlMoneyKind.values.firstWhere((kind) => kind.name == json['kind'], orElse: () => ZlMoneyKind.transfer),
      startedAt: DateTime.parse(json['startedAt'] as String),
      previewId: json['previewId'] as String?,
    );
  }

  final String key;
  final String fingerprintHash;
  final ZlMoneyKind kind;
  final DateTime startedAt;
  final String? previewId;

  Map<String, dynamic> toJson() => {
    'key': key,
    'fingerprint': fingerprintHash,
    'kind': kind.name,
    'startedAt': startedAt.toIso8601String(),
    'previewId': previewId,
  };
}

class ZlMoneyIntent {
  ZlMoneyIntent(this._wallets, {ZlSecureStore? store}) : _store = store ?? ZlSecureStore.instance;

  static const String storageKey = 'zl_pending_money';
  static const int _pollAttempts = 6;
  static const Duration _pollGap = Duration(milliseconds: 1500);
  static const Duration _requestWindow = Duration(minutes: 2);
  static const int _keyBytes = 16;

  final WalletRepository _wallets;
  final ZlSecureStore _store;
  final Random _random = Random.secure();

  _PendingMoney? _pending;
  bool _isRestored = false;

  bool get hasPending => _pending != null;

  Future<ZlMoneyOutcome> run({
    required ZlMoneyKind kind,
    required String fingerprint,
    required Future<TransactionRecord> Function(String idempotencyKey) send,
    String? previewId,
  }) async {
    await _restore();
    final hash = _hash(fingerprint);
    final held = _pending;
    if (held != null) {
      final settled = await _lookup(held, attempts: 1);
      if (settled != null) return settled;
      if (held.fingerprintHash != hash) {
        return ZlMoneyRejected(
          const ZlApiException(StepUpCopy.previousStillProcessing, code: ZlErrorCode.outcomeUnknown),
        );
      }
      return _pollHeld(held);
    }
    final started = _PendingMoney(
      key: _newKey(),
      fingerprintHash: hash,
      kind: kind,
      startedAt: DateTime.now(),
      previewId: previewId,
    );
    _pending = started;
    ZlLog.debug('money_intent.begin', {'kind': kind.name, 'key': started.key, 'fingerprint': hash});
    await _persist();
    try {
      final record = await send(started.key);
      await _clear();
      return ZlMoneyApproved(record);
    } on ZlApiException catch (error) {
      if (!_isUnknown(error)) {
        ZlLog.debug('money_intent.rejected', {'key': started.key, 'reason': error.code.name});
        await _clear();
        return ZlMoneyRejected(error);
      }
    } on Object catch (error) {
      ZlLog.warn('money_intent.unexpected', {'type': error.runtimeType.toString()});
    }
    return _pollHeld(started);
  }

  Future<TransactionRecord?> resumePending() async {
    await _restore();
    final held = _pending;
    if (held == null) return null;
    final outcome = await _lookup(held, attempts: 1);
    return outcome is ZlMoneyApproved ? outcome.record : null;
  }

  Future<void> wipe() async {
    _pending = null;
    _isRestored = true;
    await _store.delete(storageKey);
  }

  Future<ZlMoneyOutcome> _pollHeld(_PendingMoney held) async {
    final outcome = await _lookup(held, attempts: _pollAttempts);
    return outcome ?? const ZlMoneyPending();
  }

  Future<ZlMoneyOutcome?> _lookup(_PendingMoney held, {required int attempts}) async {
    for (var attempt = 0; attempt < attempts; attempt++) {
      if (attempt > 0) await Future<void>.delayed(_pollGap);
      try {
        final record = await _wallets.transferByKey(held.key);
        if (record != null) {
          await _clear();
          return ZlMoneyApproved(record);
        }
        if (_isPastRequestWindow(held)) {
          await _clear();
          return ZlMoneyRejected(const ZlApiException(StepUpCopy.transferNotExecuted));
        }
      } on ZlApiException catch (error) {
        if (error.code.endsSession) return ZlMoneyRejected(error);
      }
    }
    return null;
  }

  bool _isPastRequestWindow(_PendingMoney held) => DateTime.now().difference(held.startedAt) > _requestWindow;

  bool _isUnknown(ZlApiException error) =>
      error.code == ZlErrorCode.timeout || error.code == ZlErrorCode.outcomeUnknown;

  Future<void> _restore() async {
    if (_isRestored) return;
    _isRestored = true;
    final stored = await _store.read(storageKey);
    if (stored == null || stored.isEmpty) return;
    try {
      _pending = _PendingMoney.fromJson(jsonDecode(stored) as Map<String, dynamic>);
    } on Object {
      await _store.delete(storageKey);
    }
  }

  Future<void> _persist() async {
    final held = _pending;
    if (held == null) return;
    await _store.write(storageKey, jsonEncode(held.toJson()));
  }

  Future<void> _clear() async {
    _pending = null;
    await _store.delete(storageKey);
  }

  String _newKey() {
    final bytes = List<int>.generate(_keyBytes, (_) => _random.nextInt(256));
    return 'zl-${bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join()}';
  }

  static String _hash(String value) {
    var high = 0x811c9dc5;
    var low = 0x01000193 ^ 0x5bd1e995;
    for (final unit in utf8.encode(value)) {
      high = ((high ^ unit) * 0x01000193) & 0xFFFFFFFF;
      low = ((low ^ unit) * 0x85ebca6b) & 0xFFFFFFFF;
    }
    return '${high.toRadixString(16).padLeft(8, '0')}${low.toRadixString(16).padLeft(8, '0')}';
  }
}
