import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/corridor.dart';
import 'package:zolan/model/payment/payout_currency.dart';

class CorridorSpec {
  const CorridorSpec({required this.kind, required this.fields, this.fieldsByRecipientType = const {}});

  final CorridorKind kind;
  final List<RecipientField> fields;
  final Map<String, List<RecipientField>> fieldsByRecipientType;

  List<RecipientField> fieldsFor(String? recipientType) => [...fields, ...?fieldsByRecipientType[recipientType]];
}

class PaymentCatalog {
  const PaymentCatalog({
    required this.channels,
    required this.groups,
    required this.walletCurrencies,
    required this.walletFields,
    required this.specs,
    required this.fallbackSpec,
    required this.accountTypes,
    required this.networks,
    required this.options,
    required this.banks,
  });

  final List<PaymentChannel> channels;
  final Map<CorridorGroup, List<PayoutCurrency>> groups;
  final List<PayoutCurrency> walletCurrencies;
  final List<RecipientField> walletFields;
  final Map<PayoutCurrency, CorridorSpec> specs;
  final CorridorSpec fallbackSpec;
  final Map<CorridorKind, List<String>> accountTypes;
  final Map<CorridorKind, List<String>> networks;
  final Map<RecipientField, List<String>> options;
  final Map<PayoutCurrency, List<String>> banks;

  List<PayoutCurrency> get stablecoins => groups[CorridorGroup.stablecoin] ?? const [];

  List<PayoutCurrency> get bankCountries => [
    for (final currency in {for (final group in groups.values) ...group})
      if (!currency.isStablecoin) currency,
  ];

  List<PayoutCurrency> countriesOf(PaymentChannel channel) {
    return channel == PaymentChannel.bank ? bankCountries : walletCurrencies;
  }

  Corridor corridorOf(PaymentChannel channel, PayoutCurrency currency, {String? recipientType}) {
    if (channel != PaymentChannel.bank) {
      return Corridor(kind: CorridorKind.wallet, channel: channel, currency: currency, fields: walletFields);
    }
    final spec = specs[currency] ?? fallbackSpec;
    return Corridor(kind: spec.kind, channel: channel, currency: currency, fields: spec.fieldsFor(recipientType));
  }

  List<String> optionsOf(RecipientField field, Corridor corridor) {
    final currency = corridor.currency;
    return switch (field) {
      RecipientField.bankName => currency == null ? const [] : banks[currency] ?? const [],
      RecipientField.accountType => accountTypes[corridor.kind] ?? accountTypes[CorridorKind.bank] ?? const [],
      RecipientField.network => networks[corridor.kind] ?? const [],
      _ => options[field] ?? const [],
    };
  }
}
