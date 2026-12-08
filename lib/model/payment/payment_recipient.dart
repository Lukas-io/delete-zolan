import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/payment_channel.dart';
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
      payout: beneficiary.payout,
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
}
