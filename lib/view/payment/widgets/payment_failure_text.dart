import 'package:zolan/core/copy/step_up_copy.dart';
import 'package:zolan/model/payment/payment_result.dart';

String? paymentFailureText(PaymentResult? result) {
  final failure = result?.failure;
  if (failure == null) return null;
  return switch (failure) {
    PaymentFailure.pinIncorrect => StepUpCopy.pinIncorrect,
    PaymentFailure.pinLocked => StepUpCopy.pinLocked,
    PaymentFailure.rateLimited => _rateLimited(result!),
    PaymentFailure.stepUpAgain => StepUpCopy.stepUpAgain,
    PaymentFailure.previewChanged => StepUpCopy.previewChanged,
    PaymentFailure.payeeNotVerified => StepUpCopy.payeeNotVerified,
    PaymentFailure.blockingNotice => StepUpCopy.noticeBlocking,
    PaymentFailure.server => result!.detail,
  };
}

String? _rateLimited(PaymentResult result) {
  final wait = result.retryAfter;
  return wait == null ? result.detail : StepUpCopy.rateLimited(wait.inSeconds);
}
