import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/core/l10n/zl_l10n.dart';
import 'package:zolan/model/account/beneficiary.dart';
import 'package:zolan/model/common/payment_channel.dart';

extension BeneficiaryLabel on Beneficiary {
  String get listDetail {
    final tail = ZlFormat.maskedAccount(identifier).replaceFirst('•••• ', '');
    final source = switch (channel) {
      PaymentChannel.bank => bankName ?? ZlL10n.strings.paymentChannelLabel(channel.name),
      PaymentChannel.crypto => network ?? ZlL10n.strings.paymentChannelLabel(channel.name),
      _ => ZlL10n.strings.paymentChannelLabel(channel.name),
    };
    return '$source | $tail';
  }
}
