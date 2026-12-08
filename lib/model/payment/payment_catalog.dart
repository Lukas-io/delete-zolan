import 'package:zolan/core/validation/zl_input_rule.dart';
import 'package:zolan/model/common/crypto_network.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/corridor.dart';
import 'package:zolan/model/payment/payout_currency.dart';

class CorridorSpec {
  const CorridorSpec({
    required this.kind,
    required this.fields,
    this.fieldsByRecipientType = const {},
    this.accountNumberRule,
  });

  final CorridorKind kind;
  final List<RecipientField> fields;
  final ZlInputRule? accountNumberRule;
  final Map<String, List<RecipientField>> fieldsByRecipientType;

  List<RecipientField> fieldsFor(String? recipientType) => [...fields, ...?fieldsByRecipientType[recipientType]];
}

class PaymentCatalog {
  const PaymentCatalog({
    required this.channels,
    required this.payoutCurrencies,
    required this.defaultPayoutCodes,
    required this.groups,
    required this.walletCurrencies,
    required this.walletFields,
    required this.walletIdRule,
    required this.cryptoNetworks,
    required this.specs,
    required this.fallbackSpec,
    required this.accountTypes,
    required this.networks,
    required this.options,
    required this.banks,
  });

  final List<PaymentChannel> channels;
  final List<PayoutCurrency> payoutCurrencies;
  final Map<PaymentChannel, String> defaultPayoutCodes;
  final Map<CorridorGroup, List<PayoutCurrency>> groups;
  final List<PayoutCurrency> walletCurrencies;
  final List<RecipientField> walletFields;
  final ZlInputRule walletIdRule;
  final List<CryptoNetwork> cryptoNetworks;
  final Map<String, CorridorSpec> specs;
  final CorridorSpec fallbackSpec;
  final Map<CorridorKind, List<String>> accountTypes;
  final Map<CorridorKind, List<String>> networks;
  final Map<RecipientField, List<String>> options;
  final Map<String, List<String>> banks;

  List<PayoutCurrency> get stablecoins => groups[CorridorGroup.stablecoin] ?? const [];

  PayoutCurrency? payoutOfCode(String? code) {
    for (final currency in payoutCurrencies) {
      if (currency.code == code) return currency;
    }
    return null;
  }

  PayoutCurrency? payoutOfCountry(String? country) {
    for (final currency in payoutCurrencies) {
      if (currency.country == country) return currency;
    }
    return null;
  }

  PayoutCurrency? defaultPayoutOf(PaymentChannel channel) => payoutOfCode(defaultPayoutCodes[channel]);

  CryptoNetwork? cryptoNetworkOfLabel(String? label) {
    for (final network in cryptoNetworks) {
      if (network.label == label) return network;
    }
    return null;
  }

  List<PayoutCurrency> get bankCountries => [
    for (final currency in {for (final group in groups.values) ...group})
      if (!currency.isStablecoin) currency,
  ];

  List<PayoutCurrency> countriesOf(PaymentChannel channel) {
    return channel == PaymentChannel.bank ? bankCountries : walletCurrencies;
  }

  Corridor corridorOf(PaymentChannel channel, PayoutCurrency currency, {String? recipientType}) {
    if (channel != PaymentChannel.bank) {
      return Corridor(
        kind: CorridorKind.wallet,
        channel: channel,
        currency: currency,
        fields: walletFields,
        walletIdRule: walletIdRule,
      );
    }
    final spec = specs[currency.code] ?? fallbackSpec;
    return Corridor(
      kind: spec.kind,
      channel: channel,
      currency: currency,
      fields: spec.fieldsFor(recipientType),
      accountNumberRule: spec.accountNumberRule,
    );
  }

  List<String> optionsOf(RecipientField field, Corridor corridor) {
    final currency = corridor.currency;
    return switch (field) {
      RecipientField.bankName => currency == null ? const [] : banks[currency.code] ?? const [],
      RecipientField.accountType => accountTypes[corridor.kind] ?? accountTypes[CorridorKind.bank] ?? const [],
      RecipientField.network => _networksOf(corridor.kind),
      _ => options[field] ?? const [],
    };
  }

  List<String> _networksOf(CorridorKind kind) {
    if (kind == CorridorKind.stablecoin) return [for (final network in cryptoNetworks) network.label];
    return networks[kind] ?? const [];
  }
}
