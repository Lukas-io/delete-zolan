import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_stale_guard.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/transaction/transaction_filter.dart';
import 'package:zolan/model/transaction/transaction_filter_options.dart';

class TransactionsController extends GetxController with ZlLoads {
  TransactionsController(this._transactions);

  static const Duration searchDebounce = Duration(milliseconds: 250);

  final TransactionRepository _transactions;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<TransactionRecord> items = <TransactionRecord>[].obs;
  final Rx<TransactionFilter> filter = TransactionFilter.empty.obs;
  final Rxn<TransactionFilterOptions> options = Rxn<TransactionFilterOptions>();

  final ZlStaleGuard _guard = ZlStaleGuard();

  bool get hasChips =>
      filter.value.currency != null ||
      filter.value.type != null ||
      filter.value.from != null ||
      filter.value.to != null;

  @override
  void onReady() {
    super.onReady();
    load();
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    try {
      options.value = await _transactions.getFilterOptions();
    } on Object {
      options.value = null;
    }
  }

  Future<void> load() {
    final ticket = _guard.begin();
    final hasData = items.isNotEmpty;
    return trackLoad(
      state,
      () => _transactions.getTransactions(filter: filter.value),
      apply: items.assignAll,
      showsLoading: !hasData,
      keepsStateOnFailure: hasData,
      isStale: () => _guard.isStale(ticket),
    );
  }

  void search(String text) {
    _guard.debounce(searchDebounce, () {
      final trimmed = text.trim();
      filter.value = trimmed.isEmpty ? filter.value.copyWith(clearQuery: true) : filter.value.copyWith(query: trimmed);
      load();
    });
  }

  void apply(TransactionFilter next) {
    filter.value = next.copyWith(query: filter.value.query, clearQuery: filter.value.query == null);
    load();
  }

  void removeCurrency() {
    filter.value = filter.value.copyWith(clearCurrency: true);
    load();
  }

  void removeType() {
    filter.value = filter.value.copyWith(clearType: true);
    load();
  }

  void removeDates() {
    filter.value = filter.value.copyWith(clearDates: true);
    load();
  }

  void clearChips() {
    filter.value = filter.value.copyWith(clearCurrency: true, clearType: true, clearDates: true);
    load();
  }

  @override
  void onClose() {
    _guard.cancel();
    super.onClose();
  }
}
