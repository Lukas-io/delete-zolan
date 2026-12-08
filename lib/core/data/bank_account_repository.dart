import 'package:zolan/core/security/zl_step_up.dart';
import 'package:zolan/model/wallet/bank_account.dart';
import 'package:zolan/model/wallet/bank_directory.dart';

abstract interface class BankAccountRepository {
  Future<List<BankAccount>> list();

  Future<BankDirectory> directory();

  Future<String> resolveName({required String accountNumber, required String bankName});

  Future<BankAccount> add({
    required String accountNumber,
    required String bankName,
    required String accountName,
    TransactionAuth? auth,
  });

  Future<void> delete(String id);
}
