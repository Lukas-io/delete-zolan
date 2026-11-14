import 'package:zolan/model/transaction/transaction.dart';

enum PaymentStatus { approved, pending, wrongPin, pinLocked, rateLimited, stepUpRequired, failed }

class PaymentResult {
  const PaymentResult._(this.status, this.record, this.message, this.retryAfter);

  const PaymentResult.approved(TransactionRecord record) : this._(PaymentStatus.approved, record, null, null);

  const PaymentResult.pending() : this._(PaymentStatus.pending, null, null, null);

  const PaymentResult.wrongPin(String message) : this._(PaymentStatus.wrongPin, null, message, null);

  const PaymentResult.pinLocked(String message) : this._(PaymentStatus.pinLocked, null, message, null);

  const PaymentResult.rateLimited(String message, Duration? retryAfter)
    : this._(PaymentStatus.rateLimited, null, message, retryAfter);

  const PaymentResult.stepUpRequired(String message) : this._(PaymentStatus.stepUpRequired, null, message, null);

  const PaymentResult.failed(String message) : this._(PaymentStatus.failed, null, message, null);

  final PaymentStatus status;
  final TransactionRecord? record;
  final String? message;
  final Duration? retryAfter;

  bool get isApproved => status == PaymentStatus.approved;

  bool get isPending => status == PaymentStatus.pending;
}
