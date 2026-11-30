import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payout_currency.dart';

enum CorridorGroup { popular, stablecoin, global, asia, africa }

enum CorridorKind { bank, wallet, unitedStates, euro, southAfrica, mobileMoney, ghana, india, hongKong, stablecoin }

enum RecipientField {
  country,
  currency,
  recipientType,
  paymentType,
  routingNumber,
  ifsc,
  bankCode,
  iban,
  bankName,
  accountType,
  accountNumber,
  accountName,
  firstName,
  lastName,
  recipientName,
  address,
  city,
  state,
  zip,
  phone,
  network,
  walletAddress,
  walletId,
}

extension RecipientFieldKind on RecipientField {
  bool get isSelect => const {
    RecipientField.country,
    RecipientField.currency,
    RecipientField.recipientType,
    RecipientField.paymentType,
    RecipientField.bankName,
    RecipientField.accountType,
    RecipientField.state,
    RecipientField.network,
  }.contains(this);

  bool get isDigits => const {
    RecipientField.routingNumber,
    RecipientField.accountNumber,
    RecipientField.zip,
    RecipientField.phone,
  }.contains(this);

  bool get isPerson => const {
    RecipientField.accountName,
    RecipientField.firstName,
    RecipientField.lastName,
    RecipientField.recipientName,
  }.contains(this);
}

class Corridor {
  const Corridor({required this.kind, required this.channel, required this.fields, this.currency});

  final CorridorKind kind;
  final PaymentChannel channel;
  final PayoutCurrency? currency;
  final List<RecipientField> fields;

  bool has(RecipientField field) => fields.contains(field);

  bool get looksUpName => has(RecipientField.accountName) && has(RecipientField.accountNumber);
}

abstract final class Corridors {
  static const List<PaymentChannel> landing = [PaymentChannel.bank, PaymentChannel.alipay, PaymentChannel.wechat];

  static const Map<CorridorGroup, List<PayoutCurrency>> pickerGroups = {
    CorridorGroup.popular: [PayoutCurrency.ngn, PayoutCurrency.usd],
    CorridorGroup.stablecoin: [PayoutCurrency.usdc, PayoutCurrency.usdt],
    CorridorGroup.global: [PayoutCurrency.usd, PayoutCurrency.eur, PayoutCurrency.gbp],
    CorridorGroup.asia: [PayoutCurrency.cny, PayoutCurrency.inr, PayoutCurrency.hkd],
    CorridorGroup.africa: [PayoutCurrency.ngn, PayoutCurrency.ghs, PayoutCurrency.kes, PayoutCurrency.zar],
  };

  static const List<RecipientField> _bankFields = [
    RecipientField.country,
    RecipientField.bankName,
    RecipientField.accountType,
    RecipientField.accountNumber,
    RecipientField.accountName,
  ];

  static const List<RecipientField> _walletFields = [
    RecipientField.country,
    RecipientField.walletId,
    RecipientField.accountName,
  ];

  // TODO(design) N62: the US form draws both First and Last name and a Recipient name, one of the two is probably a leftover
  static const List<RecipientField> _unitedStatesFields = [
    RecipientField.country,
    RecipientField.recipientType,
    RecipientField.paymentType,
    RecipientField.routingNumber,
    RecipientField.bankName,
    RecipientField.accountNumber,
    RecipientField.firstName,
    RecipientField.lastName,
    RecipientField.accountType,
    RecipientField.recipientName,
    RecipientField.address,
    RecipientField.city,
    RecipientField.state,
    RecipientField.zip,
  ];

  static const List<RecipientField> _euroLead = [
    RecipientField.country,
    RecipientField.recipientType,
    RecipientField.iban,
    RecipientField.bankName,
  ];

  static const List<RecipientField> _southAfricaFields = [
    RecipientField.country,
    RecipientField.bankName,
    RecipientField.accountType,
    RecipientField.firstName,
    RecipientField.lastName,
    RecipientField.accountNumber,
    RecipientField.phone,
  ];

  // TODO(design) N66: the Mobile money frame shows Senegal but no country sheet or country list is drawn
  static const List<RecipientField> _mobileMoneyFields = [
    RecipientField.country,
    RecipientField.network,
    RecipientField.phone,
    RecipientField.firstName,
    RecipientField.lastName,
  ];

  // TODO(design) N61: the Ghana frame labels two selects Recipient type, the second is read as Account type (its sheet)
  static const List<RecipientField> _ghanaFields = [
    RecipientField.country,
    RecipientField.bankName,
    RecipientField.recipientType,
    RecipientField.accountType,
    RecipientField.accountNumber,
    RecipientField.firstName,
    RecipientField.lastName,
  ];

  static const List<RecipientField> _indiaFields = [
    RecipientField.country,
    RecipientField.recipientType,
    RecipientField.ifsc,
    RecipientField.bankName,
    RecipientField.accountNumber,
    RecipientField.firstName,
    RecipientField.lastName,
    RecipientField.recipientName,
    RecipientField.address,
  ];

  static const List<RecipientField> _hongKongFields = [
    RecipientField.country,
    RecipientField.recipientType,
    RecipientField.bankCode,
    RecipientField.bankName,
    RecipientField.accountNumber,
    RecipientField.firstName,
    RecipientField.lastName,
    RecipientField.recipientName,
    RecipientField.address,
  ];

  static const List<RecipientField> _stablecoinFields = [
    RecipientField.currency,
    RecipientField.network,
    RecipientField.walletAddress,
  ];

  // TODO(design) N60: the landing frames of every corridor draw the same three rows, so the corridor follows the picked currency
  // TODO(design) N7: the corridor details forms stop at their sheets, they continue into the generic amount, review, PIN and result steps
  static Corridor of(PaymentChannel channel, PayoutCurrency currency, {String? recipientType}) {
    if (channel != PaymentChannel.bank) {
      return Corridor(kind: CorridorKind.wallet, channel: channel, currency: currency, fields: _walletFields);
    }
    final (kind, fields) = switch (currency) {
      PayoutCurrency.usd => (CorridorKind.unitedStates, _unitedStatesFields),
      PayoutCurrency.eur => (CorridorKind.euro, _euroFields(recipientType)),
      PayoutCurrency.zar => (CorridorKind.southAfrica, _southAfricaFields),
      PayoutCurrency.kes => (CorridorKind.mobileMoney, _mobileMoneyFields),
      PayoutCurrency.ghs => (CorridorKind.ghana, _ghanaFields),
      PayoutCurrency.inr => (CorridorKind.india, _indiaFields),
      PayoutCurrency.hkd => (CorridorKind.hongKong, _hongKongFields),
      PayoutCurrency.usdc || PayoutCurrency.usdt => (CorridorKind.stablecoin, _stablecoinFields),
      _ => (CorridorKind.bank, _bankFields),
    };
    return Corridor(kind: kind, channel: channel, currency: currency, fields: fields);
  }

  static List<RecipientField> _euroFields(String? recipientType) {
    return [
      ..._euroLead,
      if (recipientType == PaymentCopy.individual) ...[RecipientField.firstName, RecipientField.lastName],
      if (recipientType == PaymentCopy.corporate) RecipientField.accountName,
    ];
  }
}
