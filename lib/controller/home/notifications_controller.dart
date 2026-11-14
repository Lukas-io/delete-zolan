import 'package:get/get.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/app_notification.dart';

class NotificationsController extends GetxController {
  NotificationsController(this._transactions);

  final TransactionRepository _transactions;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<AppNotification> items = <AppNotification>[].obs;

  Future<void> load({bool force = false}) async {
    if (state.value == LoadState.loading) return;
    if (items.isEmpty) state.value = LoadState.loading;
    try {
      final found = await _transactions.getNotifications();
      items.assignAll(found);
      state.value = LoadState.loaded;
      if (found.any((item) => !item.read)) await _transactions.markNotificationsRead();
    } catch (_) {
      if (items.isEmpty) state.value = LoadState.failed;
    }
  }
}
