import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payout_currency.dart';

class ResolvedPayee {
  const ResolvedPayee({required this.name, required this.isMatch});

  final String name;
  final bool isMatch;
}

class ScannedQr {
  const ScannedQr({required this.id, required this.name});

  final String id;
  final String name;
}

abstract interface class PayeeRepository {
  Future<ScannedQr> scanQr(PaymentChannel channel);

  Future<ResolvedPayee> resolve({
    required PaymentChannel channel,
    required PayoutCurrency payout,
    required String identifier,
    String? bankName,
    String? claimedName,
  });
}
