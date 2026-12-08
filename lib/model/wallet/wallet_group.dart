import 'package:zolan/model/common/currency.dart';

enum WalletGroup {
  cash,
  stablecoin;

  List<Currency> get currencies => [
    for (final currency in CurrencyDirectory.all)
      if (WalletGroup.of(currency) == this) currency,
  ];

  static WalletGroup of(Currency currency) => currency.isStablecoin ? WalletGroup.stablecoin : WalletGroup.cash;
}

extension WalletCurrency on Currency {
  WalletGroup get group => WalletGroup.of(this);
}
