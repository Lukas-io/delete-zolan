import 'package:flutter/widgets.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/model/payment/payment_result.dart';

String? paymentFailureText(BuildContext context, PaymentResult? result) {
  final failure = result?.failure;
  if (failure == null) return null;
  return switch (failure) {
    PaymentFailure.pinIncorrect => context.strings.stepUpPinIncorrect,
    PaymentFailure.pinLocked => context.strings.stepUpPinLocked,
    PaymentFailure.rateLimited => _rateLimited(context, result!),
    PaymentFailure.stepUpAgain => context.strings.stepUpStepUpAgain,
    PaymentFailure.previewChanged => context.strings.stepUpPreviewChanged,
    PaymentFailure.payeeNotVerified => context.strings.stepUpPayeeNotVerified,
    PaymentFailure.blockingNotice => context.strings.stepUpNoticeBlocking,
    PaymentFailure.server => result!.detail,
  };
}

String? _rateLimited(BuildContext context, PaymentResult result) {
  final wait = result.retryAfter;
  return wait == null ? result.detail : context.strings.stepUpRateLimited(wait.inSeconds);
}
