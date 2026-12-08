import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:zolan/core/guards/zl_money_guard.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/design/widgets/zl_pin_sheet.dart';
import 'package:zolan/model/common/money_flow_outcome.dart';
import 'package:zolan/model/common/money_permissions.dart';

typedef ZlMoneyAttempt = Future<MoneyFlowOutcome> Function({TransactionAuth? auth});

class ZlMoneyAuthFlow {
  const ZlMoneyAuthFlow({required this.action, required this.title, this.subtitle});

  final GuardedAction action;
  final String title;
  final String? subtitle;

  Future<MoneyFlowOutcome> submit(BuildContext context, ZlMoneyAttempt attempt) async {
    final requiresPin = Get.find<ZlMoneyGuard>().requiresPin(action);
    var outcome = requiresPin ? await _confirmWithPin(context, attempt) : await attempt();
    if (outcome == MoneyFlowOutcome.needsStepUp && context.mounted) {
      outcome = await _confirmWithPin(context, attempt);
    }
    return outcome;
  }

  Future<MoneyFlowOutcome> _confirmWithPin(BuildContext context, ZlMoneyAttempt attempt) async {
    final confirmed = await ZlStepUp.authorise<MoneyFlowOutcome>(
      context,
      title: title,
      subtitle: subtitle,
      attempt: (auth) async {
        final next = await attempt(auth: auth);
        return switch (next) {
          MoneyFlowOutcome.done || MoneyFlowOutcome.processing => ZlPinSheetResult.done(next),
          MoneyFlowOutcome.wrongPin => ZlPinSheetResult.retry(ZlL10n.strings.stepUpPinIncorrect),
          MoneyFlowOutcome.needsStepUp => ZlPinSheetResult.retry(ZlL10n.strings.stepUpStepUpAgain),
          MoneyFlowOutcome.failed => const ZlPinSheetResult.cancel(),
        };
      },
    );
    return confirmed ?? MoneyFlowOutcome.failed;
  }
}
