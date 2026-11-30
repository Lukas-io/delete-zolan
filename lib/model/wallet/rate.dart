enum RateRegion { global, africa, asia }

class RateCurrency {
  const RateCurrency({
    required this.code,
    required this.symbol,
    required this.country,
    required this.name,
    required this.region,
    this.decimals = 2,
  });

  final String code;
  final String symbol;
  final String country;
  final String name;
  final RateRegion region;
  final int decimals;

  String get flagAsset => 'assets/flags/${code.toLowerCase()}.svg';

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return code.toLowerCase().contains(needle) ||
        country.toLowerCase().contains(needle) ||
        name.toLowerCase().contains(needle);
  }
}

class ExchangeRate {
  const ExchangeRate({required this.from, required this.to, required this.rate});

  final RateCurrency from;
  final RateCurrency to;
  final double rate;
}
