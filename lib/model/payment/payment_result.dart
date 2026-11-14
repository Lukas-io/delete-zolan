import 'package:zolan/model/transaction/transaction.dart';

enum PaymentStatus { approved, wrongPin, failed }

class PaymentResult {
  const PaymentResult._(this.status, this.record, this.message);

  const PaymentResult.approved(TransactionRecord record)
    : this._(PaymentStatus.approved, record, null);

  const PaymentResult.wrongPin() : this._(PaymentStatus.wrongPin, null, null);

  const PaymentResult.failed(String message)
    : this._(PaymentStatus.failed, null, message);

  final PaymentStatus status;
  final TransactionRecord? record;
  final String? message;

  bool get isApproved => status == PaymentStatus.approved;
}
