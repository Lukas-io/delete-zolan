import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/payment_channel.dart';

extension BeneficiaryLabel on Beneficiary {
  String get listDetail {
    final tail = ZlFormat.maskedAccount(identifier).replaceFirst('•••• ', '');
    final source = switch (channel) {
      PaymentChannel.bank => bankName ?? channel.label,
      PaymentChannel.crypto => network ?? channel.label,
      _ => channel.label,
    };
    return '$source | $tail';
  }
}
