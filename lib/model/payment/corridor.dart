import 'package:zolan/core/validation/zl_input_rule.dart';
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
  const Corridor({
    required this.kind,
    required this.channel,
    required this.fields,
    this.currency,
    this.accountNumberRule,
    this.walletIdRule,
  });

  final CorridorKind kind;
  final PaymentChannel channel;
  final PayoutCurrency? currency;
  final List<RecipientField> fields;
  final ZlInputRule? accountNumberRule;
  final ZlInputRule? walletIdRule;

  bool has(RecipientField field) => fields.contains(field);

  bool get looksUpName => has(RecipientField.accountName) && has(RecipientField.accountNumber);
}
