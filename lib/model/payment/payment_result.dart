import 'package:zolan/model/transaction/transaction.dart';

enum PaymentStatus { approved, pending, wrongPin, pinLocked, rateLimited, stepUpRequired, failed }

enum PaymentFailure {
  pinIncorrect,
  pinLocked,
  rateLimited,
  stepUpAgain,
  previewChanged,
  payeeNotVerified,
  blockingNotice,
  server,
}

class PaymentResult {
  const PaymentResult._(
    this.status,
    this.record,
    this.failure,
    this.detail,
    this.retryAfter, {
    this.isRecipientSaved = true,
  });

  const PaymentResult.approved(TransactionRecord record, {bool isRecipientSaved = true})
    : this._(PaymentStatus.approved, record, null, null, null, isRecipientSaved: isRecipientSaved);

  const PaymentResult.pending() : this._(PaymentStatus.pending, null, null, null, null);

  const PaymentResult.wrongPin() : this._(PaymentStatus.wrongPin, null, PaymentFailure.pinIncorrect, null, null);

  const PaymentResult.pinLocked() : this._(PaymentStatus.pinLocked, null, PaymentFailure.pinLocked, null, null);

  const PaymentResult.rateLimited({String? detail, Duration? retryAfter})
    : this._(PaymentStatus.rateLimited, null, PaymentFailure.rateLimited, detail, retryAfter);

  const PaymentResult.stepUpRequired()
    : this._(PaymentStatus.stepUpRequired, null, PaymentFailure.stepUpAgain, null, null);

  const PaymentResult.failed(PaymentFailure failure, {String? detail})
    : this._(PaymentStatus.failed, null, failure, detail, null);

  final PaymentStatus status;
  final TransactionRecord? record;
  final PaymentFailure? failure;
  final String? detail;
  final Duration? retryAfter;
  final bool isRecipientSaved;

  bool get isApproved => status == PaymentStatus.approved;

  bool get isPending => status == PaymentStatus.pending;
}
