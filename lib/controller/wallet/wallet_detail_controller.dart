import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/model/common/currency.dart';

class WalletDetailController extends GetxController {
  WalletDetailController(this._wallets, this.currency);

  final WalletController _wallets;
  final Currency currency;

  @override
  void onReady() {
    super.onReady();
    _wallets.load(isQuiet: _wallets.wallets.isNotEmpty);
  }

  Future<void> reload() => _wallets.load(isQuiet: true);
}
