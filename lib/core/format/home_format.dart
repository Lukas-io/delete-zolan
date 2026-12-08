import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/transaction/transaction.dart';

abstract final class HomeFormat {
  static final RegExp _identifierRun = RegExp(r'\d[\d\s-]{2,}\d');
  static final RegExp _separators = RegExp(r'[\s-]');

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
}
