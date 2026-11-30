import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/transaction/transaction_filter.dart';

class TransactionsController extends GetxController {
  TransactionsController(this._transactions);

  static const Duration searchDebounce = Duration(milliseconds: 250);

  final TransactionRepository _transactions;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<TransactionRecord> items = <TransactionRecord>[].obs;
  final Rx<TransactionFilter> filter = TransactionFilter.empty.obs;

  Timer? _debounce;
  int _generation = 0;
  bool _isClosed = false;

  bool get hasChips =>
      filter.value.currency != null ||
      filter.value.type != null ||
      filter.value.from != null ||
      filter.value.to != null;

  Future<void> open() {
    _debounce?.cancel();
    items.clear();
    filter.value = TransactionFilter.empty;
    state.value = LoadState.idle;
    return load();
  }

  Future<void> load() async {
    // TODO(suggest): the debounce and ticket guard is repeated in five controllers, extract one helper
    final generation = ++_generation;
    if (items.isEmpty) state.value = LoadState.loading;
    try {
      final found = await _transactions.getTransactions(filter: filter.value);
      if (_isClosed || generation != _generation) return;
      items.assignAll(found);
      state.value = LoadState.loaded;
      // TODO(suggest): the failure is swallowed, keep a typed error for the failed state
    } catch (_) {
      if (_isClosed || generation != _generation) return;
      if (items.isEmpty) state.value = LoadState.failed;
    }
  }

  void search(String text) {
    _debounce?.cancel();
    _debounce = Timer(searchDebounce, () {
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
    _isClosed = true;
    _debounce?.cancel();
    super.onClose();
  }
}
