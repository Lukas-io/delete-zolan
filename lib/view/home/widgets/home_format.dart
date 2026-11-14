import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/home/transaction_type_option.dart';
import 'package:zolan/model/transaction/transaction.dart';

abstract final class HomeFormat {
  static final RegExp _identifierRun = RegExp(r'\d[\d\s-]{2,}\d');
  static final RegExp _separators = RegExp(r'[\s-]');

  static String date(DateTime value) => ZlFormat.ordinalDate(value);

  static String dateTime(DateTime value) => '${date(value)}, ${ZlFormat.time(value)}';

  static String filterDate(DateTime value) => ZlFormat.numericDate(value);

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

  static String signed(Money amount, {required bool isCredit}) => ZlFormat.signedMoney(amount, credit: isCredit);

  static String maskedCounterparty(String value) {
    return value.replaceAllMapped(_identifierRun, (match) {
      final digits = match[0]!.replaceAll(_separators, '');
      return '•••• ${digits.substring(digits.length - 4)}';
    });
  }

  static String receiptOf(TransactionRecord record) {
    final rate = rateOf(record);
    final lines = <String>[
      HomeCopy.receiptTitle,
      signed(record.amount, isCredit: record.isCredit),
      '${HomeCopy.recipient}: ${maskedCounterparty(record.counterparty)}',
      if (rate.isNotEmpty) '${HomeCopy.exchangeRate}: $rate',
      '${HomeCopy.transactionType}: ${typeLabel(record)}',
      '${HomeCopy.status}: ${record.status.label}',
      '${HomeCopy.dateAndTime}: ${dateTime(record.createdAt)}',
      '${HomeCopy.reference}: ${record.reference}',
    ];
    return lines.join('\n');
  }
}
