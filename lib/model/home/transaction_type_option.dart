import 'package:zolan/core/copy/home_copy.dart';
import 'package:zolan/model/transaction/transaction.dart';

enum TransactionTypeOption {
  all(HomeCopy.allType, null),
  conversion(HomeCopy.conversion, TransactionType.conversion),
  withdrawal(HomeCopy.withdrawal, TransactionType.withdrawal),
  funding(HomeCopy.funding, TransactionType.deposit),
  transfer(HomeCopy.transfer, TransactionType.transfer),
  payment(HomeCopy.payment, TransactionType.payment);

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
