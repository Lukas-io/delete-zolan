import 'package:zolan/core/copy/transactions_copy.dart';
import 'package:zolan/model/transaction/transaction.dart';

enum TransactionTypeOption {
  all(TransactionsCopy.allType, null),
  conversion(TransactionsCopy.conversion, TransactionType.conversion),
  withdrawal(TransactionsCopy.withdrawal, TransactionType.withdrawal),
  funding(TransactionsCopy.funding, TransactionType.deposit),
  transfer(TransactionsCopy.transfer, TransactionType.transfer),
  payment(TransactionsCopy.payment, TransactionType.payment);

  const TransactionTypeOption(this.label, this.type);

  final String label;
  final TransactionType? type;

  static TransactionTypeOption of(TransactionType? type) {
    return TransactionTypeOption.values.firstWhere(
      (option) => option.type == type,
      orElse: () => TransactionTypeOption.all,
    );
  }
}
