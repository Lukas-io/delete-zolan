import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/l10n/zl_strings.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_format.dart';
import 'package:zolan/model/payment/payment_recipient.dart';

extension ZlRecipientLabels on ZlStrings {
  String recipientHolderLabel(PaymentRecipient recipient) =>
      recipient.isBank ? (recipient.bankName ?? '') : paymentReviewMethod(recipient.channel.name);

  String recipientFullSubtitle(PaymentRecipient recipient) =>
      PaymentFormat.pair(recipientHolderLabel(recipient), recipient.identifier);

  String recipientShortSubtitle(PaymentRecipient recipient) => PaymentFormat.pair(
    recipientHolderLabel(recipient),
    recipient.isBank ? PaymentFormat.lastFour(recipient.identifier) : recipient.identifier,
  );

  String beneficiaryListDetail(Beneficiary beneficiary) {
    final tail = ZlFormat.maskedAccount(beneficiary.identifier).replaceFirst('•••• ', '');
    final source = switch (beneficiary.channel) {
      PaymentChannel.bank => beneficiary.bankName ?? paymentChannelLabel(beneficiary.channel.name),
      PaymentChannel.crypto => beneficiary.network ?? paymentChannelLabel(beneficiary.channel.name),
      _ => paymentChannelLabel(beneficiary.channel.name),
    };
    return '$source | $tail';
  }
}
