import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet_group.dart';

class WalletDetailController extends GetxController {
  WalletDetailController(this._wallets, Currency initial)
    : group = initial.group.obs,
      page = initial.group.currencies.indexOf(initial).obs;

  final WalletController _wallets;

  final Rx<WalletGroup> group;
  final RxInt page;

  Currency get currency => group.value.currencies[page.value];

  @override
  void onReady() {
    super.onReady();
    _wallets.load(isQuiet: _wallets.wallets.isNotEmpty);
  }

  void selectGroup(WalletGroup next) {
    if (next == group.value) return;
    group.value = next;
    page.value = 0;
  }

  void setPage(int index) => page.value = index;

  Future<void> reload() => _wallets.load(isQuiet: true);
}
