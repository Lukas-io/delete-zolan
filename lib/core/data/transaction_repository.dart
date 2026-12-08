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
