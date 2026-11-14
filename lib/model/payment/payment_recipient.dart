import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_format.dart';
import 'package:zolan/model/payment/payout_currency.dart';

class PaymentRecipient {
  const PaymentRecipient({
    required this.channel,
    required this.name,
    required this.identifier,
    required this.payout,
    this.bankName,
    this.accountType,
    this.beneficiary,
  });

  factory PaymentRecipient.fromBeneficiary(Beneficiary beneficiary) {
    return PaymentRecipient(
      channel: beneficiary.channel,
      name: beneficiary.name,
      identifier: beneficiary.identifier,
      payout: PayoutCurrency.fromCountry(beneficiary.country),
      bankName: beneficiary.bankName,
      beneficiary: beneficiary,
    );
  }

  final PaymentChannel channel;
  final String name;
  final String identifier;
  final PayoutCurrency payout;
  final String? bankName;
  final String? accountType;
  final Beneficiary? beneficiary;

  bool get isBank => channel == PaymentChannel.bank;

  String get holderLabel =>
      isBank ? (bankName ?? '') : PaymentCopy.reviewMethod(channel);

  String get fullSubtitle => PaymentFormat.pair(holderLabel, identifier);

  String get shortSubtitle => PaymentFormat.pair(
    holderLabel,
    isBank ? PaymentFormat.lastFour(identifier) : identifier,
  );
}
