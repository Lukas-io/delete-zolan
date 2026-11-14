import 'package:intl/intl.dart';
import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/home/transaction_type_option.dart';
import 'package:zolan/model/transaction/transaction.dart';

abstract final class HomeFormat {
  static String ordinal(int day) {
    if (day >= 11 && day <= 13) return '${day}th';
    return switch (day % 10) {
      1 => '${day}st',
      2 => '${day}nd',
      3 => '${day}rd',
      _ => '${day}th',
    };
  }

  static String date(DateTime value) {
    return '${ordinal(value.day)} ${DateFormat('MMM yyyy', 'en_US').format(value)}';
  }

  static String dateTime(DateTime value) => '${date(value)}, ${ZlFormat.time(value)}';

  static String filterDate(DateTime value) => DateFormat('dd-MM-yyyy', 'en_US').format(value);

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

  static String receiptOf(TransactionRecord record) {
    final rate = rateOf(record);
    final lines = <String>[
      HomeCopy.receiptTitle,
      signed(record.amount, isCredit: record.isCredit),
      '${HomeCopy.recipient}: ${record.counterparty}',
      if (rate.isNotEmpty) '${HomeCopy.exchangeRate}: $rate',
      '${HomeCopy.transactionType}: ${typeLabel(record)}',
      '${HomeCopy.status}: ${record.status.label}',
      '${HomeCopy.dateAndTime}: ${dateTime(record.createdAt)}',
      '${HomeCopy.reference}: ${record.reference}',
      if (record.note != null) '${HomeCopy.description}: ${record.note}',
    ];
    return lines.join('\n');
  }
}
