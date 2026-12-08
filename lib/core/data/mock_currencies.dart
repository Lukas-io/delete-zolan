import 'package:zolan/model/common/currency.dart';

abstract final class MockCurrencies {
  static const Currency ngn = Currency(
    code: 'NGN',
    name: 'Nigerian Naira',
    walletName: 'Nigeria Naira',
    accountTitle: 'Naira account',
    defaultConvertCode: 'USD',
    fundingCode: 'NGN',
    symbol: '₦',
    decimals: 2,
    isStablecoin: false,
  );
  static const Currency usd = Currency(
    code: 'USD',
    name: 'US Dollar',
    walletName: 'United States Dollar',
    accountTitle: 'USD account',
    defaultConvertCode: 'NGN',
    fundingCode: 'USD',
    symbol: r'$',
    decimals: 2,
    isStablecoin: false,
  );
  static const Currency gbp = Currency(
    code: 'GBP',
    name: 'British Pound',
    walletName: 'British Pound',
    accountTitle: 'GBP account',
    defaultConvertCode: 'USD',
    fundingCode: 'GBP',
    symbol: '£',
    decimals: 2,
    isStablecoin: false,
  );
  static const Currency eur = Currency(
    code: 'EUR',
    name: 'Euro',
    walletName: 'Euro',
    accountTitle: 'EUR account',
    defaultConvertCode: 'USD',
    fundingCode: 'EUR',
    symbol: '€',
    decimals: 2,
    isStablecoin: false,
  );
  static const Currency usdt = Currency(
    code: 'USDT',
    name: 'Tether',
    walletName: 'USDT',
    accountTitle: 'USDT',
    defaultConvertCode: 'USD',
    fundingCode: 'NGN',
    symbol: r'$',
    decimals: 6,
    isStablecoin: true,
  );
  static const Currency usdc = Currency(
    code: 'USDC',
    name: 'USD Coin',
    walletName: 'USDC',
    accountTitle: 'USDC',
    defaultConvertCode: 'USD',
    fundingCode: 'NGN',
    symbol: r'$',
    decimals: 6,
    isStablecoin: true,
  );

  static const List<Currency> all = [ngn, usd, gbp, eur, usdt, usdc];
}
