class Currency {
  const Currency({
    required this.code,
    required this.name,
    required this.walletName,
    required this.accountTitle,
    required this.defaultConvertCode,
    required this.fundingCode,
    required this.symbol,
    required this.decimals,
    required this.isStablecoin,
  });

  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      code: json['code'] as String,
      name: json['name'] as String,
      walletName: json['walletName'] as String,
      accountTitle: json['accountTitle'] as String,
      defaultConvertCode: json['defaultConvertCode'] as String,
      fundingCode: json['fundingCode'] as String,
      symbol: json['symbol'] as String,
      decimals: json['decimals'] as int,
      isStablecoin: json['isStablecoin'] as bool,
    );
  }

  static const int displayDecimals = 2;

  final String code;
  final String name;
  final String walletName;
  final String accountTitle;
  final String defaultConvertCode;
  final String fundingCode;
  final String symbol;
  final int decimals;
  final bool isStablecoin;

  String get flagAsset => 'assets/flags/${code.toLowerCase()}.svg';

  bool get isFiat => !isStablecoin;

  static Currency? tryFromCode(String? code) => CurrencyDirectory.of(code);

  static Currency fromCode(String code) {
    return tryFromCode(code) ?? (throw FormatException('Unknown currency', code));
  }

  @override
  bool operator ==(Object other) => other is Currency && other.code == code;

  @override
  int get hashCode => code.hashCode;

  @override
  String toString() => code;
}

abstract final class CurrencyDirectory {
  static List<Currency> _served = const [];

  static List<Currency> get all => _served;

  static Currency? get primary => _served.firstOrNull;

  static void load(List<Currency> served) => _served = List.unmodifiable(served);

  static Currency? of(String? code) {
    final upper = code?.toUpperCase();
    for (final currency in _served) {
      if (currency.code == upper) return currency;
    }
    return null;
  }

  static int rankOf(Currency currency) => _served.indexOf(currency);
}
