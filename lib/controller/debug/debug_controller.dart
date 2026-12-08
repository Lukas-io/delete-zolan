import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/model/common/currency.dart';

class DebugController extends GetxController {
  DebugController(this._wallets, this._walletList);

  final WalletRepository _wallets;
  final WalletController _walletList;

  // TODO(api): deposits arrive by webhook, this only exists to test the mock ledger
  Future<void> simulateDeposit() async {
    await _wallets.checkForDeposit(Currency.ngn);
    await _walletList.load(isQuiet: true);
  }
}
