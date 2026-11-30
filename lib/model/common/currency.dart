import 'package:zolan/model/common/crypto_network.dart';

enum Currency {
  ngn('NGN', 'Nigerian Naira', '₦', 2, false),
  usd('USD', 'US Dollar', r'$', 2, false),
  gbp('GBP', 'British Pound', '£', 2, false),
  eur('EUR', 'Euro', '€', 2, false),
  usdt('USDT', 'Tether', r'$', 6, true),
  usdc('USDC', 'USD Coin', r'$', 6, true);

  const Currency(this.code, this.name, this.symbol, this.decimals, this.isStablecoin);

  static const int displayDecimals = 2;

  final String code;
  final String name;
  final String symbol;
  final int decimals;
  final bool isStablecoin;

  String get flagAsset => 'assets/flags/${code.toLowerCase()}.svg';

  bool get isFiat => !isStablecoin;

  // TODO(api): GAPS S5, no network endpoint exists, the list is client side
  List<CryptoNetwork> get networks => switch (this) {
    Currency.usdt => const [CryptoNetwork.tron, CryptoNetwork.ethereum, CryptoNetwork.bsc],
    Currency.usdc => const [CryptoNetwork.ethereum, CryptoNetwork.solana, CryptoNetwork.polygon],
    _ => const [],
  };

  static Currency fromCode(String code) {
    final upper = code.toUpperCase();
    return Currency.values.firstWhere((currency) => currency.code == upper, orElse: () => Currency.usd);
  }
}
