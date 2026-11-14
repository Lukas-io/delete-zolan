import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/model/common/currency.dart';

enum WalletGroup {
  cash(WalletCopy.cash, [Currency.ngn, Currency.usd, Currency.gbp, Currency.eur]),
  stablecoin(WalletCopy.stablecoin, [Currency.usdt, Currency.usdc]);

  const WalletGroup(this.label, this.currencies);

  final String label;
  final List<Currency> currencies;

  static WalletGroup of(Currency currency) => currency.isStablecoin ? WalletGroup.stablecoin : WalletGroup.cash;
}

extension WalletCurrency on Currency {
  WalletGroup get group => WalletGroup.of(this);

  bool get needsBvn => this == Currency.ngn;

  String get accountActionLabel => isStablecoin ? WalletCopy.getAddress : Copy.getAccount;
}
