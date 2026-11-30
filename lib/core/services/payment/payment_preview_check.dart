import 'package:zolan/model/payment/payment_preview.dart';
import 'package:zolan/model/payment/payment_result.dart';

abstract final class PaymentPreviewCheck {
  static PaymentResult? refusalFor(PaymentPreview preview) {
    if (!preview.isPayeeMatch) return const PaymentResult.failed(PaymentFailure.payeeNotVerified);
    if (preview.hasBlockingNotice) return const PaymentResult.failed(PaymentFailure.blockingNotice);
    return null;
  }
}
