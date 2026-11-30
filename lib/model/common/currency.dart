enum Currency {
  ngn('NGN', 'Nigerian Naira', '₦', 0.00065, false),
  usd('USD', 'US Dollar', r'$', 1.0, false),
  gbp('GBP', 'British Pound', '£', 1.27, false),
  eur('EUR', 'Euro', '€', 1.08, false),
  usdt('USDT', 'Tether', r'$', 1.0, true),
  usdc('USDC', 'USD Coin', r'$', 1.0, true);

  const Currency(this.code, this.name, this.symbol, this.usdPerUnit, this.isStablecoin);

  final String code;
  final String name;
  final String symbol;
  // TODO(api): hard-coded rate, remove when quotes come from the server
  final double usdPerUnit;
  final bool isStablecoin;

  String get flagAsset => 'assets/flags/${code.toLowerCase()}.svg';

  int get decimals => 2;

  bool get isFiat => !isStablecoin;

  static Currency fromCode(String code) {
    final upper = code.toUpperCase();
    return Currency.values.firstWhere((currency) => currency.code == upper, orElse: () => Currency.usd);
  }
}
