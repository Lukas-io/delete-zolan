import 'package:zolan/core/data/mock_currencies.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_temp_files.dart';
import 'package:zolan/model/transaction/app_notification.dart';
import 'package:zolan/model/transaction/transaction.dart';
import 'package:zolan/model/transaction/transaction_filter.dart';
import 'package:zolan/model/transaction/transaction_filter_options.dart';

abstract interface class TransactionRepository {
  Future<List<TransactionRecord>> getTransactions({TransactionFilter? filter, int limit = 50, int offset = 0});

  Future<List<TransactionRecord>> getRecent({int count = 5});

  Future<TransactionRecord> getTransaction(String id);

  Future<TransactionFilterOptions> getFilterOptions();

  Future<List<AppNotification>> getNotifications();

  Future<void> markNotificationsRead();

  Future<int> unreadNotificationCount();

  Future<String> exportStatement({DateTime? from, DateTime? to});
}

class MockTransactionRepository implements TransactionRepository {
  MockTransactionRepository(this._ledger);

  final MockLedger _ledger;

  @override
  Future<List<TransactionRecord>> getTransactions({TransactionFilter? filter, int limit = 50, int offset = 0}) async {
    await MockLatency.wait(MockCall.list);
    final active = filter ?? TransactionFilter.empty;
    final matching = _ledger.transactions.where(active.matches).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    if (offset >= matching.length) return const [];
    final end = offset + limit > matching.length ? matching.length : offset + limit;
    return List<TransactionRecord>.unmodifiable(matching.sublist(offset, end));
  }

  @override
  Future<List<TransactionRecord>> getRecent({int count = 5}) async {
    await MockLatency.wait(MockCall.list);
    final sorted = [..._ledger.transactions]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<TransactionRecord>.unmodifiable(sorted.take(count));
  }

  @override
  Future<TransactionRecord> getTransaction(String id) async {
    await MockLatency.wait();
    for (final record in _ledger.transactions) {
      if (record.id == id) return record;
    }
    throw const ZlApiException('Transaction not found.');
  }

  @override
  Future<TransactionFilterOptions> getFilterOptions() async {
    // TODO(api): GAPS S38, no endpoint serves the filter options
    await MockLatency.wait();
    return const TransactionFilterOptions(
      currencies: [
        MockCurrencies.ngn,
        MockCurrencies.usd,
        MockCurrencies.eur,
        MockCurrencies.gbp,
        MockCurrencies.usdc,
        MockCurrencies.usdt,
      ],
      types: [TransactionType.conversion, TransactionType.withdrawal, TransactionType.deposit],
    );
  }

  @override
  Future<List<AppNotification>> getNotifications() async {
    // TODO(api): GAPS S40, the server must say which tab (For you or General) a notification belongs to
    await MockLatency.wait(MockCall.list);
    final byId = {for (final record in _ledger.transactions) record.id: record};
    final sorted = [for (final item in _ledger.notifications) item.copyWith(transaction: byId[item.transactionId])]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<AppNotification>.unmodifiable(sorted);
  }

  @override
  Future<void> markNotificationsRead() async {
    await MockLatency.wait();
    for (var index = 0; index < _ledger.notifications.length; index++) {
      final item = _ledger.notifications[index];
      if (!item.read) _ledger.notifications[index] = item.copyWith(read: true);
    }
    _ledger.notifyChanged();
  }

  @override
  Future<int> unreadNotificationCount() async {
    await MockLatency.wait();
    return _ledger.notifications.where((item) => !item.read).length;
  }

  @override
  Future<String> exportStatement({DateTime? from, DateTime? to}) async {
    await MockLatency.wait(MockCall.action);
    await MockLatency.wait(MockCall.action);
    final end = to ?? DateTime.now();
    final start = from ?? end.subtract(const Duration(days: 30));
    final file = await ZlTempFiles.create('zolan_statement_${_stamp(start)}_${_stamp(end)}.pdf', _mockStatementBytes);
    return file.path;
  }

  static final List<int> _mockStatementBytes = '%PDF-1.4\n%%EOF\n'.codeUnits;

  static String _stamp(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}$month$day';
  }
}
