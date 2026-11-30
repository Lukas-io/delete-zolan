import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_loads.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/core/data/bank_account_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/model/wallet/bank_account.dart';

class BankAccountsController extends GetxController with ZlNotices, ZlLoads {
  BankAccountsController(this._repository);

  final BankAccountRepository _repository;

  final Rx<LoadState> state = LoadState.idle.obs;
  final RxList<BankAccount> items = <BankAccount>[].obs;
  final RxBool isRemoving = false.obs;

  @override
  void onReady() {
    super.onReady();
    load();
  }

  Future<void> load() => trackLoad(
    state,
    _repository.list,
    apply: items.assignAll,
    showsLoading: items.isEmpty,
    keepsStateOnFailure: items.isNotEmpty,
  );

  Future<void> remove(BankAccount account) async {
    isRemoving.value = true;
    try {
      await _repository.delete(account.id);
      items.removeWhere((item) => item.id == account.id);
    } on ZlApiException catch (error) {
      notifyFailure(error);
    } finally {
      isRemoving.value = false;
    }
  }
}
