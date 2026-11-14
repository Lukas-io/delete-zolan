import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/transaction/transaction_filter.dart';

class AccountTransactionsController extends GetxController {
  AccountTransactionsController(this._transactions);

  static const Duration searchDelay = Duration(milliseconds: 300);

  final TransactionRepository _transactions;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<TransactionRecord> items = <TransactionRecord>[].obs;
  final Rxn<TransactionType> type = Rxn<TransactionType>();
  String _query = '';
  Timer? _debounce;

  @override
  void onClose() {
    _debounce?.cancel();
    super.onClose();
  }

  void resetFilters() {
    _debounce?.cancel();
    _query = '';
    type.value = null;
  }

  Future<void> load() async {
    if (items.isEmpty) state.value = LoadState.loading;
    try {
      final filter = TransactionFilter(type: type.value, query: _query);
      items.assignAll(await _transactions.getTransactions(filter: filter, limit: 100));
      state.value = LoadState.loaded;
    } on ZlApiException catch (error) {
      state.value = items.isEmpty ? LoadState.failed : LoadState.loaded;
      ZlToast.error(error.message);
    }
  }

  void search(String value) {
    _query = value.trim();
    _debounce?.cancel();
    _debounce = Timer(searchDelay, load);
  }

  void setType(TransactionType? value) {
    type.value = value;
    load();
  }
}
