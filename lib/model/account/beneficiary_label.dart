import 'package:zolan/core/copy/payment_copy.dart';
import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/payment_channel.dart';

extension BeneficiaryLabel on Beneficiary {
  String get listDetail {
    final tail = ZlFormat.maskedAccount(identifier).replaceFirst('•••• ', '');
    final source = switch (channel) {
      PaymentChannel.bank => bankName ?? PaymentCopy.channelLabel(channel),
      PaymentChannel.crypto => network ?? PaymentCopy.channelLabel(channel),
      _ => PaymentCopy.channelLabel(channel),
    };
    return '$source | $tail';
  }
}
