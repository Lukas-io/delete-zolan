import 'package:zolan/l10n/zl_strings.dart';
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
}
