import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/core/l10n/zl_option_labels.dart';
import 'package:zolan/model/home/transaction_type_option.dart';
import 'package:zolan/model/transaction/transaction.dart';

abstract final class HomeFormat {
  static final RegExp _identifierRun = RegExp(r'\d[\d\s-]{2,}\d');
  static final RegExp _separators = RegExp(r'[\s-]');

  static String typeLabel(TransactionRecord record) =>
      ZlL10n.strings.transactionTypeLabel(TransactionTypeOption.of(record.type));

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
      ZlL10n.strings.transactionsReceiptTitle,
      ZlFormat.signedMoney(record.amount, credit: record.isCredit),
      '${ZlL10n.strings.transactionsRecipient}: ${maskedCounterparty(record.counterparty)}',
      if (rate.isNotEmpty) '${ZlL10n.strings.transactionsExchangeRate}: $rate',
      '${ZlL10n.strings.transactionsTransactionType}: ${typeLabel(record)}',
      '${ZlL10n.strings.transactionsStatus}: ${ZlL10n.strings.transactionsStatusLabel(record.status.name)}',
      '${ZlL10n.strings.transactionsDateAndTime}: ${ZlFormat.ordinalDateTime(record.createdAt)}',
      '${ZlL10n.strings.transactionsReference}: ${record.reference}',
    ];
    return lines.join('\n');
  }
}
