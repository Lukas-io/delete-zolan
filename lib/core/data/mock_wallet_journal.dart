import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/payment/payment_preview.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/transaction/transaction.dart';

class MockStoredPreview {
  MockStoredPreview(this.preview, this.recipient);

  final PaymentPreview preview;
  final PaymentRecipient recipient;
  String? consumedBy;
}

class MockJournalEntry {
  MockJournalEntry({
    required this.key,
    required this.requestHash,
    required this.record,
    required this.debits,
    required this.credits,
    required this.visibleAt,
    this.isApplied = true,
  });

  factory MockJournalEntry.fromJson(Map<String, dynamic> json) {
    return MockJournalEntry(
      key: json['key'] as String,
      requestHash: json['requestHash'] as String,
      record: TransactionRecord.fromJson(json['record'] as Map<String, dynamic>),
      debits: [for (final item in json['debits'] as List<dynamic>) Money.fromJson(item as Map<String, dynamic>)],
      credits: [for (final item in json['credits'] as List<dynamic>) Money.fromJson(item as Map<String, dynamic>)],
      visibleAt: DateTime.parse(json['visibleAt'] as String),
      isApplied: false,
    );
  }

  final String key;
  final String requestHash;
  final List<Money> debits;
  final List<Money> credits;
  final DateTime visibleAt;
  TransactionRecord record;
  bool isApplied;

  Map<String, dynamic> toJson() => {
    'key': key,
    'requestHash': requestHash,
    'record': record.toJson(),
    'debits': [for (final item in debits) item.toJson()],
    'credits': [for (final item in credits) item.toJson()],
    'visibleAt': visibleAt.toIso8601String(),
  };
}
