import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/core/data/mock_currencies.dart';

class DebugController extends GetxController {
  DebugController(this._wallets, this._walletList);

  final WalletRepository _wallets;
  final WalletController _walletList;

  // TODO(api): GAPS S102, deposits arrive by webhook, this only exists to test the mock ledger
  Future<void> simulateDeposit() async {
    await _wallets.checkForDeposit(MockCurrencies.ngn);
    await _walletList.load(isQuiet: true);
  }
}
