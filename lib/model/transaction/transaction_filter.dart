import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/transaction/transaction.dart';

class TransactionFilter {
  const TransactionFilter({
    this.type,
    this.status,
    this.currency,
    this.channel,
    this.from,
    this.to,
    this.query,
  });

  factory TransactionFilter.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    final status = json['status'] as String?;
    final currency = json['currency'] as String?;
    final channel = json['channel'] as String?;
    final from = json['from'] as String?;
    final to = json['to'] as String?;
    return TransactionFilter(
      type: type == null ? null : TransactionType.fromCode(type),
      status: status == null ? null : TransactionStatus.fromCode(status),
      currency: currency == null ? null : Currency.fromCode(currency),
      channel: channel == null ? null : PaymentChannel.fromCode(channel),
      from: from == null ? null : DateTime.parse(from),
      to: to == null ? null : DateTime.parse(to),
      query: json['query'] as String?,
    );
  }

  static const TransactionFilter empty = TransactionFilter();

  final TransactionType? type;
  final TransactionStatus? status;
  final Currency? currency;
  final PaymentChannel? channel;
  final DateTime? from;
  final DateTime? to;
  final String? query;

  bool get isEmpty =>
      type == null &&
      status == null &&
      currency == null &&
      channel == null &&
      from == null &&
      to == null &&
      (query == null || query!.trim().isEmpty);

  int get activeCount {
    var count = 0;
    if (type != null) count++;
    if (status != null) count++;
    if (currency != null) count++;
    if (channel != null) count++;
    if (from != null || to != null) count++;
    if (query != null && query!.trim().isNotEmpty) count++;
    return count;
  }

  bool matches(TransactionRecord record) {
    if (type != null && record.type != type) return false;
    if (status != null && record.status != status) return false;
    if (currency != null && record.currency != currency) return false;
    if (channel != null && record.channel != channel) return false;
    final start = from;
    if (start != null) {
      final day = DateTime(start.year, start.month, start.day);
      if (record.createdAt.isBefore(day)) return false;
    }
    final end = to;
    if (end != null) {
      final nextDay = DateTime(
        end.year,
        end.month,
        end.day,
      ).add(const Duration(days: 1));
      if (!record.createdAt.isBefore(nextDay)) return false;
    }
    final text = query?.trim().toLowerCase();
    if (text != null && text.isNotEmpty) {
      final haystack =
          '${record.counterparty} ${record.reference} ${record.title} ${record.note ?? ''}'
              .toLowerCase();
      if (!haystack.contains(text)) return false;
    }
    return true;
  }

  TransactionFilter copyWith({
    TransactionType? type,
    TransactionStatus? status,
    Currency? currency,
    PaymentChannel? channel,
    DateTime? from,
    DateTime? to,
    String? query,
    bool clearType = false,
    bool clearStatus = false,
    bool clearCurrency = false,
    bool clearChannel = false,
    bool clearDates = false,
    bool clearQuery = false,
  }) {
    return TransactionFilter(
      type: clearType ? null : (type ?? this.type),
      status: clearStatus ? null : (status ?? this.status),
      currency: clearCurrency ? null : (currency ?? this.currency),
      channel: clearChannel ? null : (channel ?? this.channel),
      from: clearDates ? null : (from ?? this.from),
      to: clearDates ? null : (to ?? this.to),
      query: clearQuery ? null : (query ?? this.query),
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type?.name,
    'status': status?.name,
    'currency': currency?.code,
    'channel': channel?.code,
    'from': from?.toIso8601String(),
    'to': to?.toIso8601String(),
    'query': query,
  };
}
