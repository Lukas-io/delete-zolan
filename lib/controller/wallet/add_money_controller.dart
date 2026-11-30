import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/controller/common/zl_notices.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/zl_notice.dart';
import 'package:zolan/model/wallet/wallet.dart';

enum AddMoneyStep { checking, methods, bank, crypto }

// TODO(rebuild): 0b part 2, live only while the add money flow is open
class AddMoneyController extends GetxController with ZlNotices {
  AddMoneyController(this._repository, this._wallets);

  final WalletRepository _repository;
  final WalletController _wallets;

  final Rx<AddMoneyStep> step = AddMoneyStep.checking.obs;
  final Rx<Currency> currency = Currency.ngn.obs;
  final RxBool isConfirming = false.obs;

  Wallet get bankWallet => _wallets.walletOf(currency.value.isStablecoin ? Currency.ngn : currency.value);

  Wallet get cryptoWallet => _wallets.walletOf(currency.value.isStablecoin ? currency.value : Currency.usdt);

  Future<void> prepare(Currency initial) async {
    currency.value = initial;
    isConfirming.value = false;
    step.value = AddMoneyStep.checking;
    if (_wallets.wallets.isEmpty) await _wallets.load(isQuiet: true);
    step.value = AddMoneyStep.methods;
  }

  void showMethods() => step.value = AddMoneyStep.methods;

  void showBank() => step.value = AddMoneyStep.bank;

  void showCrypto() => step.value = AddMoneyStep.crypto;

  Future<void> createAddress(Currency target) async {
    step.value = AddMoneyStep.checking;
    try {
      // TODO(design): network picker before a stablecoin address is created (GAPS S5)
      await _wallets.createAccount(target);
      step.value = AddMoneyStep.crypto;
    } catch (_) {
      notify(ZlNoticeKind.somethingWentWrong);
      step.value = AddMoneyStep.methods;
    }
  }

  void showCardNotice() => notify(ZlNoticeKind.cardComingSoon);

  Future<bool> confirmPaid() async {
    if (isConfirming.value) return false;
    isConfirming.value = true;
    try {
      final deposit = await _repository.checkForDeposit(bankWallet.currency);
      await _wallets.load(isQuiet: true);
      if (deposit == null) return false;
      notify(ZlNoticeKind.paymentReceived);
      return true;
    } catch (_) {
      notify(ZlNoticeKind.addMoneyFailed);
      return false;
    } finally {
      isConfirming.value = false;
    }
  }
}
