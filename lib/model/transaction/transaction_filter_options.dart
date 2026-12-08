import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/transaction/transaction.dart';

class TransactionFilterOptions {
  const TransactionFilterOptions({required this.currencies, required this.types});

  final List<Currency> currencies;
  final List<TransactionType> types;
}
