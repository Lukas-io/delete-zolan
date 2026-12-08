import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/core/data/transaction_repository.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/transaction/app_notification.dart';

class NotificationsController extends GetxController with ZlLoads {
  NotificationsController(this._transactions);

  final TransactionRepository _transactions;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<AppNotification> items = <AppNotification>[].obs;
  final RxBool isGeneral = false.obs;

  List<AppNotification> get visible => items.where((item) => item.isGeneral == isGeneral.value).toList();

  void selectGeneral(bool value) => isGeneral.value = value;

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() async {
    if (state.value == LoadState.loading) return;
    final hasData = items.isNotEmpty;
    await trackLoad(
      state,
      _fetchAndMarkRead,
      apply: items.assignAll,
      showsLoading: !hasData,
      keepsStateOnFailure: hasData,
    );
  }

  Future<List<AppNotification>> _fetchAndMarkRead() async {
    final found = await _transactions.getNotifications();
    if (found.any((item) => !item.read)) await _transactions.markNotificationsRead();
    return found;
  }
}
