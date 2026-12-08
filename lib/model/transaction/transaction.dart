import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';

enum TransactionType {
  deposit,
  withdrawal,
  transfer,
  conversion,
  payment;

  static TransactionType fromCode(String? code) {
    return TransactionType.values.firstWhere((type) => type.name == code, orElse: () => TransactionType.transfer);
  }
}

enum TransactionDirection {
  credit,
  debit;

  static TransactionDirection fromCode(String? code) {
    return TransactionDirection.values.firstWhere(
      (direction) => direction.name == code,
      orElse: () => TransactionDirection.debit,
    );
  }
}

enum TransactionStatus {
  pending,
  success,
  failed;

  static TransactionStatus fromCode(String? code) {
    return TransactionStatus.values.firstWhere(
      (status) => status.name == code,
      orElse: () => TransactionStatus.pending,
    );
  }
}

class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.type,
    required this.status,
    required this.amount,
    required this.direction,
    required this.total,
    required this.counterparty,
    required this.reference,
    required this.fees,
    required this.createdAt,
    required this.channel,
    this.counterAmount,
    this.note,
  });

  factory TransactionRecord.fromJson(Map<String, dynamic> json) {
    final counter = json['counterAmount'] as Map<String, dynamic>?;
    return TransactionRecord(
      id: json['id'] as String,
      type: TransactionType.fromCode(json['type'] as String?),
      status: TransactionStatus.fromCode(json['status'] as String?),
      amount: Money.fromJson(json['amount'] as Map<String, dynamic>),
      direction: TransactionDirection.fromCode(json['direction'] as String?),
      total: Money.fromJson(json['total'] as Map<String, dynamic>),
      counterparty: json['counterparty'] as String,
      reference: json['reference'] as String,
      fees: Money.fromJson(json['fees'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
      channel: PaymentChannel.fromCode(json['channel'] as String?),
      counterAmount: counter == null ? null : Money.fromJson(counter),
      note: json['note'] as String?,
    );
  }

  final String id;
  final TransactionType type;
  final TransactionStatus status;
  final Money amount;
  final TransactionDirection direction;
  final Money total;
  final String counterparty;
  final String reference;
  final Money fees;
  final DateTime createdAt;
  final PaymentChannel channel;
  final Money? counterAmount;
  final String? note;

  Currency get currency => amount.currency;

  bool get isCredit => direction == TransactionDirection.credit;

  bool get isPending => status == TransactionStatus.pending;

  bool get isFailed => status == TransactionStatus.failed;

  TransactionRecord copyWith({
    String? id,
    TransactionType? type,
    TransactionStatus? status,
    Money? amount,
    TransactionDirection? direction,
    Money? total,
    String? counterparty,
    String? reference,
    Money? fees,
    DateTime? createdAt,
    PaymentChannel? channel,
    Money? counterAmount,
    String? note,
  }) {
    return TransactionRecord(
      id: id ?? this.id,
      type: type ?? this.type,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      direction: direction ?? this.direction,
      total: total ?? this.total,
      counterparty: counterparty ?? this.counterparty,
      reference: reference ?? this.reference,
      fees: fees ?? this.fees,
      createdAt: createdAt ?? this.createdAt,
      channel: channel ?? this.channel,
      counterAmount: counterAmount ?? this.counterAmount,
      note: note ?? this.note,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'status': status.name,
    'amount': amount.toJson(),
    'direction': direction.name,
    'total': total.toJson(),
    'counterparty': counterparty,
    'reference': reference,
    'fees': fees.toJson(),
    'createdAt': createdAt.toIso8601String(),
    'channel': channel.code,
    'counterAmount': counterAmount?.toJson(),
    'note': note,
  };
}
