import 'package:zolan/model/common/payment_channel.dart';

class RatePayoutOption {
  const RatePayoutOption({required this.channel, required this.label});

  final PaymentChannel channel;
  final String label;
}
