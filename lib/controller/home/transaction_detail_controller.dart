import 'package:get/get.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/transaction.dart';

class TransactionDetailController extends GetxController {
  TransactionDetailController(this._transactions);

  final TransactionRepository _transactions;

  final Rx<LoadState> state = LoadState.idle.obs;
  final Rxn<TransactionRecord> record = Rxn<TransactionRecord>();

  Future<void> load(String id) async {
    if (record.value?.id != id) record.value = null;
    state.value = LoadState.loading;
    try {
      record.value = await _transactions.getTransaction(id);
      state.value = LoadState.loaded;
    } catch (_) {
      state.value = LoadState.failed;
    }
  }
}
