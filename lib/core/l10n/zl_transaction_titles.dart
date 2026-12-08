import 'package:zolan/l10n/zl_strings.dart';
import 'package:zolan/model/transaction/transaction.dart';

extension ZlTransactionTitles on ZlStrings {
  String transactionTitle(TransactionRecord record) {
    if (record.type == TransactionType.conversion) return _conversionTitle(record);
    return transactionsTitleOf(record.type.name, record.counterparty);
  }

  String _conversionTitle(TransactionRecord record) {
    final target = record.counterAmount?.currency.code;
    if (target == null) return transactionsConversionFallback;
    return transactionsConversionPair(record.amount.currency.code, target);
  }
}
