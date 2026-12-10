import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/payment_channel.dart';

enum GuardedAction {
  send,
  convert,
  withdraw,
  addMoney,
  createAccount,
  addBeneficiary,
  addBankAccount,
  exportStatement,
  withdrawCrypto,
}

class ActionPermission {
  const ActionPermission({
    required this.isAllowed,
    this.reason,
    this.message,
    this.disabledChannels = const {},
    this.details = const {},
    this.requiresPin = true,
  });

  const ActionPermission.allowed({this.disabledChannels = const {}, this.requiresPin = true})
    : isAllowed = true,
      reason = null,
      message = null,
      details = const {};

  final bool isAllowed;
  final ZlErrorCode? reason;
  final String? message;
  final Set<PaymentChannel> disabledChannels;
  final Map<String, Object?> details;
  final bool requiresPin;
}

class MoneyPermissions {
  const MoneyPermissions({required this.actions, required this.expiresAt});

  final Map<GuardedAction, ActionPermission> actions;
  final DateTime expiresAt;

  ActionPermission? of(GuardedAction action) => actions[action];

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);
}
