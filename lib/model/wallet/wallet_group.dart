import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/core/copy/wallet_copy.dart';
import 'package:zolan/model/common/currency.dart';

enum WalletGroup {
  cash(WalletCopy.cash),
  stablecoin(WalletCopy.stablecoin);

  const WalletGroup(this.label);

  final String label;

  List<Currency> get currencies => [
    for (final currency in CurrencyDirectory.all)
      if (WalletGroup.of(currency) == this) currency,
  ];

  static WalletGroup of(Currency currency) => currency.isStablecoin ? WalletGroup.stablecoin : WalletGroup.cash;
}

extension WalletCurrency on Currency {
  WalletGroup get group => WalletGroup.of(this);

  String get accountActionLabel => isStablecoin ? WalletCopy.getAddress : Copy.getAccount;
}
