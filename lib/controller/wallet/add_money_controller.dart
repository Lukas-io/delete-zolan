import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/core/data/wallet_repository.dart';
import 'package:zolan/design/widgets/zl_toast.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/wallet/wallet.dart';

enum AddMoneyStep { checking, kyc, methods, bank, crypto }

class AddMoneyController extends GetxController {
  AddMoneyController(this._repository, this._wallets);

  static const Map<Currency, int> _mockDepositMajor = {
    Currency.ngn: 50000,
    Currency.usd: 100,
    Currency.gbp: 100,
    Currency.eur: 100,
    Currency.usdt: 100,
    Currency.usdc: 100,
  };
  static const int _defaultMockDepositMajor = 100;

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
    final isCleared = await _wallets.isKycCleared();
    step.value = isCleared ? AddMoneyStep.methods : AddMoneyStep.kyc;
  }

  void showMethods() => step.value = AddMoneyStep.methods;

  void showBank() => step.value = AddMoneyStep.bank;

  void showCrypto() => step.value = AddMoneyStep.crypto;

  Future<void> createAddress(Currency target) async {
    step.value = AddMoneyStep.checking;
    try {
      await _wallets.createAccount(target);
      step.value = AddMoneyStep.crypto;
    } catch (_) {
      ZlToast.error(Copy.somethingWentWrong);
      step.value = AddMoneyStep.methods;
    }
  }

  void showCardNotice() => ZlToast.show(WalletCopy.cardComingSoon);

  Future<bool> confirmPaid() async {
    if (isConfirming.value) return false;
    isConfirming.value = true;
    final target = bankWallet.currency;
    final source = _repository;
    try {
      if (source case final MockDepositSource deposits) {
        final major = _mockDepositMajor[target] ?? _defaultMockDepositMajor;
        await deposits.deposit(amount: Money(major.toDouble(), target), channel: PaymentChannel.bank);
      } else {
        await _wallets.load(isQuiet: true);
        return false;
      }
      await _wallets.load(isQuiet: true);
      ZlToast.success(WalletCopy.paymentReceived);
      return true;
    } catch (_) {
      ZlToast.error(WalletCopy.addMoneyFailed);
      return false;
    } finally {
      isConfirming.value = false;
    }
  }
}
