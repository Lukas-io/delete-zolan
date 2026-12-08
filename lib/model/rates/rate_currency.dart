enum RateRegion { global, africa, asia }

class RateCurrency {
  const RateCurrency({
    required this.code,
    required this.symbol,
    required this.country,
    required this.name,
    required this.region,
    required this.flagAsset,
    this.decimals = 2,
    this.isLive = true,
  });

  final String code;
  final String symbol;
  final String country;
  final String name;
  final RateRegion region;
  final String flagAsset;
  final int decimals;
  final bool isLive;

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return code.toLowerCase().contains(needle) ||
        country.toLowerCase().contains(needle) ||
        name.toLowerCase().contains(needle);
  }
}
