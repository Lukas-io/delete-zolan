import 'package:zolan/core/format/home_format.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_option_labels.dart';
import 'package:zolan/l10n/zl_strings.dart';
import 'package:zolan/model/home/transaction_type_option.dart';
import 'package:zolan/model/transaction/transaction.dart';

extension ZlReceiptLabels on ZlStrings {
  String transactionTypeOf(TransactionRecord record) => transactionTypeLabel(TransactionTypeOption.of(record.type));

  List<(String, String)> receiptRowsOf(TransactionRecord record) {
    final rate = HomeFormat.rateOf(record);
    final note = record.note;
    return [
      (transactionsRecipient, record.counterparty),
      if (rate.isNotEmpty) (transactionsExchangeRate, rate),
      (transactionsTransactionType, transactionTypeOf(record)),
      (transactionsStatus, transactionsStatusLabel(record.status.name)),
      (transactionsDateAndTime, ZlFormat.ordinalDateTime(record.createdAt)),
      (transactionsReference, record.reference),
      if (note != null) (transactionsDescription, note),
    ];
  }
}
