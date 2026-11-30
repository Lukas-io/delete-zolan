import 'package:get/get.dart';
import 'package:zolan/controller/wallet/wallet_controller.dart';
import 'package:zolan/model/common/crypto_network.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/wallet/wallet.dart';

class WalletAddressController extends GetxController {
  WalletAddressController(this._wallets, this.currency) : network = _initialNetwork(_wallets, currency).obs;

  final WalletController _wallets;
  final Currency currency;

  // TODO(api): GAPS S5, switching network must return the deposit address of that network
  final Rx<CryptoNetwork?> network;

  Wallet get wallet => _wallets.walletOf(currency);

  String get address => wallet.accountDetails?.walletAddress ?? '';

  List<CryptoNetwork> get networks => currency.networks;

  void selectNetwork(CryptoNetwork next) => network.value = next;

  static CryptoNetwork? _initialNetwork(WalletController wallets, Currency currency) {
    final current = wallets.walletOf(currency).accountDetails?.network;
    if (current != null) return current;
    return currency.networks.isEmpty ? null : currency.networks.first;
  }
}
