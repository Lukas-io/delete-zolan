import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/transaction.dart';

class TransactionDetailController extends GetxController with ZlLoads {
  TransactionDetailController(this._transactions, this.transactionId);

  final TransactionRepository _transactions;
  final String transactionId;

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rxn<TransactionRecord> record = Rxn<TransactionRecord>();

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() {
    return trackLoad(state, () => _transactions.getTransaction(transactionId), apply: (found) => record.value = found);
  }
}
