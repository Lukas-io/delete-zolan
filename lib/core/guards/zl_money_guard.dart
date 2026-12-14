import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/core/data/permissions_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/guards/zl_denial_presenter.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/security/zl_device_signals.dart';
import 'package:zolan/core/services/zl_remote_config.dart';
import 'package:zolan/model/common/money_permissions.dart';
import 'package:zolan/model/common/payment_channel.dart';

class ZlGuardDenial {
  const ZlGuardDenial({required this.code, required this.action, this.channel, this.message, this.details = const {}});

  final ZlErrorCode code;
  final GuardedAction action;
  final PaymentChannel? channel;
  final String? message;
  final Map<String, Object?> details;
}

class ZlMoneyGuard extends GetxService {
  ZlMoneyGuard(this._repository, this._config, this._signals);

  final PermissionsRepository _repository;
  final ZlRemoteConfig _config;
  final ZlDeviceSignals _signals;

  final Rxn<MoneyPermissions> permissions = Rxn<MoneyPermissions>();
  final Rxn<ZlErrorCode> loadFailure = Rxn<ZlErrorCode>();
  Future<void>? _inflight;
  StreamSubscription<void>? _invalidations;
  bool _isEnsuring = false;

  @override
  void onInit() {
    super.onInit();
    ever<int>(_signals.reportCount, (_) => invalidate());
    _invalidations = _repository.invalidations.listen((_) => _onServerChange());
  }

  @override
  void onClose() {
    unawaited(_invalidations?.cancel());
    super.onClose();
  }

  bool get isFresh {
    final current = permissions.value;
    return current != null && !current.isExpiredAt(DateTime.now());
  }

  Set<PaymentChannel> disabledChannelsFor(GuardedAction action) {
    final fromPermission = permissions.value?.of(action)?.disabledChannels ?? const <PaymentChannel>{};
    return {...fromPermission, ..._config.disabledChannels};
  }

  bool requiresPin(GuardedAction action) => permissions.value?.of(action)?.requiresPin ?? true;

  bool can(GuardedAction action, {PaymentChannel? channel}) => _decide(action, channel) == null;

  Future<void> prefetch() => isFresh ? Future<void>.value() : _refresh();

  void _onServerChange() {
    final wasLoaded = permissions.value != null;
    invalidate();
    unawaited(_config.refresh(force: true));
    if (wasLoaded) unawaited(prefetch());
  }

  void invalidate() {
    permissions.value = null;
    loadFailure.value = null;
  }

  void clear() {
    invalidate();
    _signals.isRestrictedByServer.value = false;
  }

  Future<ZlGuardDenial?> check(GuardedAction action, {PaymentChannel? channel}) async {
    if (!isFresh) await _refresh();
    return _decide(action, channel);
  }

  Future<bool> ensure(BuildContext context, GuardedAction action, {PaymentChannel? channel}) async {
    if (_isEnsuring) return false;
    _isEnsuring = true;
    try {
      while (true) {
        final denial = await check(action, channel: channel);
        if (denial == null) return true;
        if (!context.mounted) return false;
        final shouldRetry = await ZlDenialPresenter.present(context, denial);
        if (!shouldRetry) return false;
      }
    } finally {
      _isEnsuring = false;
    }
  }

  Future<void> require(GuardedAction action, {PaymentChannel? channel}) async {
    final denial = await check(action, channel: channel);
    if (denial == null) return;
    throw ZlApiException(
      denial.message ?? _readableReason(denial.code),
      code: ZlErrorCode.guardRefused,
      details: {'reason': denial.code.wire, 'action': action.name},
    );
  }

  String _readableReason(ZlErrorCode code) {
    final strings = ZlL10n.strings;
    return switch (code) {
      ZlErrorCode.kycTierRequired => strings.kycCardBody,
      ZlErrorCode.channelDisabled => strings.guardChannelDisabledBody,
      ZlErrorCode.deviceRestricted => strings.guardDeviceRestrictedBody,
      ZlErrorCode.maintenance => strings.guardMaintenanceBody,
      ZlErrorCode.upgradeRequired => strings.guardUpdateBody,
      _ => strings.guardUnavailableBody,
    };
  }

  Future<void> _refresh() {
    final running = _inflight;
    if (running != null) return running;
    return _inflight = _load().whenComplete(() => _inflight = null);
  }

  Future<void> _load() async {
    try {
      permissions.value = await _repository.load();
      loadFailure.value = null;
    } on ZlApiException catch (error) {
      loadFailure.value = error.code;
    }
  }

  ZlGuardDenial? _decide(GuardedAction action, PaymentChannel? channel) {
    ZlGuardDenial denial(ZlErrorCode code, {String? message, Map<String, Object?> details = const {}}) =>
        ZlGuardDenial(code: code, action: action, channel: channel, message: message, details: details);

    if (_signals.isMoneyBlocked.value) return denial(ZlErrorCode.deviceRestricted);
    if (_config.needsUpdate) return denial(ZlErrorCode.upgradeRequired);
    if (_config.isMaintenance) return denial(ZlErrorCode.maintenance);
    final failure = loadFailure.value;
    if (!isFresh && failure == ZlErrorCode.upgradeRequired) return denial(ZlErrorCode.upgradeRequired);
    if (!isFresh && failure == ZlErrorCode.maintenance) return denial(ZlErrorCode.maintenance);
    final permission = permissions.value?.of(action);
    if (permission == null) return denial(ZlErrorCode.offline);
    if (!permission.isAllowed) {
      return denial(permission.reason ?? ZlErrorCode.unknown, message: permission.message, details: permission.details);
    }
    if (!isFresh) return denial(ZlErrorCode.offline);
    if (channel != null && disabledChannelsFor(action).contains(channel)) return denial(ZlErrorCode.channelDisabled);
    if (action == GuardedAction.convert && _config.isConvertDisabled) return denial(ZlErrorCode.channelDisabled);
    return null;
  }
}
