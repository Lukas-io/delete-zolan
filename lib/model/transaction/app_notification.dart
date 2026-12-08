import 'package:zolan/model/transaction/transaction.dart';

enum NotificationKind {
  transaction,
  accountReady,
  verified,
  signIn,
  rate;

  bool get isGeneral => this == NotificationKind.rate;

  static NotificationKind fromCode(String? code) {
    return NotificationKind.values.firstWhere((kind) => kind.name == code, orElse: () => NotificationKind.accountReady);
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.kind,
    this.transactionId,
    this.transaction,
    this.read = false,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      kind: NotificationKind.fromCode(json['kind'] as String?),
      transactionId: json['transactionId'] as String?,
      read: json['read'] as bool? ?? false,
    );
  }

  final String id;
  final String title;
  final DateTime createdAt;
  final NotificationKind kind;
  final String? transactionId;
  final TransactionRecord? transaction;
  final bool read;

  bool get isGeneral => kind.isGeneral;

  AppNotification copyWith({TransactionRecord? transaction, bool? read}) {
    return AppNotification(
      id: id,
      title: title,
      createdAt: createdAt,
      kind: kind,
      transactionId: transactionId,
      transaction: transaction ?? this.transaction,
      read: read ?? this.read,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'createdAt': createdAt.toIso8601String(),
    'kind': kind.name,
    'transactionId': transactionId,
    'read': read,
  };
}
