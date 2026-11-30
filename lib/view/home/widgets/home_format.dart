import 'package:zolan/core/copy/transactions_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/home/transaction_type_option.dart';
import 'package:zolan/model/transaction/transaction.dart';

abstract final class HomeFormat {
  static final RegExp _identifierRun = RegExp(r'\d[\d\s-]{2,}\d');
  static final RegExp _separators = RegExp(r'[\s-]');

  static String titleOf(TransactionRecord record) {
    return switch (record.type) {
      TransactionType.transfer || TransactionType.payment => record.counterparty,
      _ => record.title,
    };
  }

  static String typeLabel(TransactionRecord record) => TransactionTypeOption.of(record.type).label;

  static String rateOf(TransactionRecord record) {
    final counter = record.counterAmount;
    if (counter == null || counter.amount == 0) return '';
    return '${ZlFormat.rate(record.amount.amount / counter.amount)}/${counter.currency.symbol}1';
  }

  static String maskedCounterparty(String value) {
    return value.replaceAllMapped(_identifierRun, (match) {
      final digits = match[0]!.replaceAll(_separators, '');
      return '•••• ${digits.substring(digits.length - 4)}';
    });
  }

  static String receiptOf(TransactionRecord record) {
    final rate = rateOf(record);
    final lines = <String>[
      TransactionsCopy.receiptTitle,
      ZlFormat.signedMoney(record.amount, credit: record.isCredit),
      '${TransactionsCopy.recipient}: ${maskedCounterparty(record.counterparty)}',
      if (rate.isNotEmpty) '${TransactionsCopy.exchangeRate}: $rate',
      '${TransactionsCopy.transactionType}: ${typeLabel(record)}',
      '${TransactionsCopy.status}: ${record.status.label}',
      '${TransactionsCopy.dateAndTime}: ${ZlFormat.ordinalDateTime(record.createdAt)}',
      '${TransactionsCopy.reference}: ${record.reference}',
    ];
    return lines.join('\n');
  }
}
