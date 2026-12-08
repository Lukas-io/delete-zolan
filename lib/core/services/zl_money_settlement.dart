import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/core/services/zl_money_intent.dart';
import 'package:zolan/model/common/money_flow_outcome.dart';
import 'package:zolan/model/transaction/transaction.dart';

abstract final class ZlMoneySettlement {
  static Future<MoneyFlowOutcome> settle(
    ZlMoneyOutcome outcome, {
    required Future<void> Function(TransactionRecord record) onApproved,
    required void Function() onPending,
    required void Function() onStepUpUnavailable,
    required void Function(ZlApiException error) onFailure,
  }) async {
    switch (outcome) {
      case ZlMoneyApproved(:final record):
        await onApproved(record);
        return MoneyFlowOutcome.done;
      case ZlMoneyPending():
        onPending();
        return MoneyFlowOutcome.processing;
      case ZlMoneyRejected(:final error):
        return _reject(error, onStepUpUnavailable: onStepUpUnavailable, onFailure: onFailure);
    }
  }

  static MoneyFlowOutcome _reject(
    ZlApiException error, {
    required void Function() onStepUpUnavailable,
    required void Function(ZlApiException error) onFailure,
  }) {
    switch (error.code) {
      case ZlErrorCode.pinIncorrect:
        return MoneyFlowOutcome.wrongPin;
      case ZlErrorCode.stepUpRequired:
        final methods = error.details['methods'];
        if (methods is List && !ZlStepUp.canSatisfy(methods)) {
          onStepUpUnavailable();
          return MoneyFlowOutcome.failed;
        }
        return MoneyFlowOutcome.needsStepUp;
      default:
        onFailure(error);
        return MoneyFlowOutcome.failed;
    }
  }
}
