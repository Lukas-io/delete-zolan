import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/log/zl_log.dart';
import 'package:zolan/model/common/device_signals.dart';
import 'package:zolan/model/common/money_permissions.dart';

abstract interface class PermissionsRepository {
  Stream<void> get invalidations;

  Future<MoneyPermissions> load();

  Future<void> reportSignals(ZlSignalReport report);
}

class MockPermissionsRepository implements PermissionsRepository {
  MockPermissionsRepository(this._store) {
    ever(MockSwitches.deniedActions, (_) => _invalidations.add(null));
    ever(MockSwitches.disabledChannels, (_) => _invalidations.add(null));
    ever(MockSwitches.permissionsUnavailable, (_) => _invalidations.add(null));
    ever(MockSwitches.forceUpdate, (_) => _invalidations.add(null));
    ever(MockSwitches.maintenance, (_) => _invalidations.add(null));
    ever(MockSwitches.convertDisabled, (_) => _invalidations.add(null));
    ever(MockSwitches.configNotice, (_) => _invalidations.add(null));
  }

  static const Duration _lifetime = Duration(seconds: 30);
  // TODO(api): the server refuses these with 403 KYC_TIER_REQUIRED, permissions are not a server call
  static const Set<GuardedAction> _kycGated = {
    GuardedAction.send,
    GuardedAction.convert,
    GuardedAction.addMoney,
    GuardedAction.createAccount,
  };

  // TODO(api): GAPS S70
  static const Map<GuardedAction, bool> _requiresPin = {
    GuardedAction.send: true,
    GuardedAction.convert: true,
    GuardedAction.withdraw: true,
    GuardedAction.addMoney: false,
    GuardedAction.createAccount: false,
    GuardedAction.addBeneficiary: false,
    GuardedAction.addBankAccount: true,
    GuardedAction.exportStatement: false,
    GuardedAction.withdrawCrypto: false,
  };

  final MockAccountStore _store;
  final StreamController<void> _invalidations = StreamController<void>.broadcast();

  @override
  Stream<void> get invalidations => _invalidations.stream;

  @override
  Future<MoneyPermissions> load() async {
    await MockLatency.wait();
    if (MockSwitches.permissionsUnavailable.value) {
      throw const ZlApiException('Permissions unavailable.', code: ZlErrorCode.offline);
    }
    return MoneyPermissions(
      actions: {for (final action in GuardedAction.values) action: _permissionOf(action)},
      expiresAt: DateTime.now().add(_lifetime),
    );
  }

  @override
  Future<void> reportSignals(ZlSignalReport report) async {
    ZlLog.warn('device_signals.reported', report.toJson());
  }

  ActionPermission _permissionOf(GuardedAction action) {
    final denial = MockSwitches.deniedActions.value[action];
    if (denial != null) return ActionPermission(isAllowed: false, reason: denial.code);
    if (_kycGated.contains(action) && !_store.user.canMoveMoney) {
      return const ActionPermission(isAllowed: false, reason: ZlErrorCode.kycTierRequired);
    }
    return ActionPermission.allowed(
      requiresPin: _requiresPin[action] ?? true,
      disabledChannels: action == GuardedAction.send ? MockSwitches.disabledChannels.value : const {},
    );
  }
}
