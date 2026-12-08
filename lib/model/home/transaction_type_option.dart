import 'package:zolan/model/transaction/transaction.dart';

enum TransactionTypeOption {
  all(null),
  conversion(TransactionType.conversion),
  withdrawal(TransactionType.withdrawal),
  funding(TransactionType.deposit),
  transfer(TransactionType.transfer),
  payment(TransactionType.payment);

  const TransactionTypeOption(this.type);

  final TransactionType? type;

  static TransactionTypeOption of(TransactionType? type) {
    return TransactionTypeOption.values.firstWhere(
      (option) => option.type == type,
      orElse: () => TransactionTypeOption.all,
    );
  }
}
