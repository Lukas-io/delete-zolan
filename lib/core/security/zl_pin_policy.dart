import 'package:get/get.dart';
import 'package:zolan/model/common/money_permissions.dart';

class ZlPinPolicy extends GetxService {
  static const Map<GuardedAction, bool> requiresPin = {
    GuardedAction.send: true,
    GuardedAction.convert: true,
    // TODO(rebuild): phase 3, the withdraw flow and the payment PIN screen read this policy
    GuardedAction.withdraw: true,
    GuardedAction.addMoney: false,
    GuardedAction.createAccount: false,
    GuardedAction.addBeneficiary: false,
    GuardedAction.exportStatement: false,
    GuardedAction.withdrawCrypto: false,
  };

  bool requires(GuardedAction action) => requiresPin[action] ?? false;
}
