import 'package:zolan/model/transaction/transaction.dart';

abstract final class TransactionsCopy {
  static const String title = 'Transactions';
  static const String filters = 'Filters';
  static const String currency = 'Currency';
  static const String type = 'Type';
  static const String date = 'Date';
  static const String all = 'All';
  static const String allType = 'All type';
  static const String conversion = 'Conversion';
  static const String withdrawal = 'Withdrawal';
  static const String funding = 'Funding';
  static const String transfer = 'Transfer';
  static const String payment = 'Payment';
  static const String allTime = 'All time';
  static const String lastWeek = 'Last week';
  static const String lastMonth = 'Last month';
  static const String custom = 'Custom';
  static const String from = 'From';
  static const String to = 'To';
  static const String datePlaceholder = 'DD-MM-YYYY';
  static const String applyFilter = 'Apply Filter';
  static const String summary = 'Transactions summary';
  static const String recipient = 'Recipient';
  static const String exchangeRate = 'Exchange rate';
  static const String transactionType = 'Transaction type';
  static const String status = 'Status';
  static const String dateAndTime = 'Date & Time';
  static const String reference = 'Reference';
  static const String description = 'Description';
  static const String downloadReceipt = 'Download receipt';
  static const String reportTransaction = 'Report Transactions';
  static const String receiptTitle = 'Zolan receipt';
  static const String conversionFallback = 'Currency conversion';

  static String statusLabel(TransactionStatus status) {
    return switch (status) {
      TransactionStatus.pending => 'Pending',
      TransactionStatus.success => 'Successful',
      TransactionStatus.failed => 'Failed',
    };
  }

  static String conversionPair(String from, String to) => '$from to $to';

  static String toRecipient(String counterparty) => 'To $counterparty';

  static String titleOf(TransactionRecord record) {
    final counterparty = record.counterparty;
    return switch (record.type) {
      TransactionType.deposit => 'Deposit from $counterparty',
      TransactionType.withdrawal => 'Withdrawal to $counterparty',
      TransactionType.transfer => 'Sent to $counterparty',
      TransactionType.conversion => _conversionTitle(record),
      TransactionType.payment => 'Payment to $counterparty',
    };
  }

  static String _conversionTitle(TransactionRecord record) {
    final target = record.counterAmount?.currency.code;
    return target == null ? conversionFallback : conversionPair(record.amount.currency.code, target);
  }
}
