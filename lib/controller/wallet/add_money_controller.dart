import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet.dart';

enum AddMoneyStep { checking, methods, bank }

class AddMoneyController extends GetxController {
  AddMoneyController(this._wallets, this._session, Currency initial)
    : currency = initial.obs,
      step = (_wallets.wallets.isEmpty ? AddMoneyStep.checking : AddMoneyStep.methods).obs;

  final WalletController _wallets;
  final SessionController _session;

  final Rx<AddMoneyStep> step;
  final Rx<Currency> currency;

  Wallet get bankWallet => _wallets.walletOf(currency.value.isStablecoin ? Currency.ngn : currency.value);

  bool get isBusiness => _session.isBusiness;

  bool get isKycComplete => _session.user.value?.canMoveMoney ?? false;

  @override
  Future<void> onReady() async {
    super.onReady();
    if (step.value != AddMoneyStep.checking) return;
    await _wallets.load(isQuiet: true);
    step.value = AddMoneyStep.methods;
  }

  void showMethods() => step.value = AddMoneyStep.methods;

  void showBank() => step.value = AddMoneyStep.bank;

  Future<void> confirmPaid() => _wallets.load(isQuiet: true);
}
