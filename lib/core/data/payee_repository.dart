import 'package:zolan/core/data/mock_copy.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_directory.dart';
import 'package:zolan/model/payment/payout_currency.dart';

class ResolvedPayee {
  const ResolvedPayee({required this.name, required this.isMatch});

  final String name;
  final bool isMatch;
}

abstract interface class PayeeRepository {
  Future<ResolvedPayee> resolve({
    required PaymentChannel channel,
    required PayoutCurrency payout,
    required String identifier,
    String? bankName,
    String? claimedName,
  });
}

class MockPayeeRepository implements PayeeRepository {
  const MockPayeeRepository();

  static const int _saltLimit = 12;

  static ResolvedPayee evaluate({
    required PaymentChannel channel,
    required PayoutCurrency payout,
    required String identifier,
    String? claimedName,
  }) {
    final outcome = MockSwitches.payeeName.value;
    if (outcome == MockPayeeName.unresolved) {
      throw const ZlApiException(MockCopy.payeeUnresolved, code: ZlErrorCode.payeeUnresolved);
    }
    final registered = PaymentDirectory.holderFor(
      channel == PaymentChannel.bank ? '${payout.code}$identifier' : identifier,
    );
    final claimed = claimedName?.trim() ?? '';
    if (claimed.isEmpty) return ResolvedPayee(name: registered, isMatch: true);
    if (outcome == MockPayeeName.mismatch) {
      return ResolvedPayee(name: _otherThan(claimed, identifier), isMatch: false);
    }
    return ResolvedPayee(name: claimed, isMatch: true);
  }

  static String _otherThan(String claimed, String identifier) {
    for (var salt = 0; salt < _saltLimit; salt++) {
      final candidate = PaymentDirectory.holderFor('$identifier$salt');
      if (candidate != claimed) return candidate;
    }
    return PaymentDirectory.holderFor('$identifier$claimed');
  }

  @override
  Future<ResolvedPayee> resolve({
    required PaymentChannel channel,
    required PayoutCurrency payout,
    required String identifier,
    String? bankName,
    String? claimedName,
  }) async {
    await MockLatency.wait();
    return evaluate(channel: channel, payout: payout, identifier: identifier, claimedName: claimedName);
  }
}
