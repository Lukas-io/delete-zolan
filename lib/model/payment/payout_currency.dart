class PayoutCurrency {
  const PayoutCurrency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.country,
    required this.flagAsset,
    required this.settlementCode,
    required this.decimals,
    this.isStablecoin = false,
  });

  factory PayoutCurrency.fromJson(Map<String, dynamic> json) {
    return PayoutCurrency(
      code: json['code'] as String,
      name: json['name'] as String,
      symbol: json['symbol'] as String,
      country: json['country'] as String,
      flagAsset: json['flagAsset'] as String,
      settlementCode: json['settlementCode'] as String,
      decimals: json['decimals'] as int,
      isStablecoin: json['isStablecoin'] as bool? ?? false,
    );
  }

  final String code;
  final String name;
  final String symbol;
  final String country;
  final String flagAsset;
  final String settlementCode;
  final int decimals;
  final bool isStablecoin;

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'symbol': symbol,
    'country': country,
    'flagAsset': flagAsset,
    'settlementCode': settlementCode,
    'decimals': decimals,
    'isStablecoin': isStablecoin,
  };

  @override
  bool operator ==(Object other) => other is PayoutCurrency && other.code == code;

  @override
  int get hashCode => code.hashCode;
}
