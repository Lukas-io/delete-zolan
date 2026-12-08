import 'package:zolan/core/data/mock_copy.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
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

class MockPayeeRepository implements PayeeRepository {
  const MockPayeeRepository();

  static const int _saltLimit = 12;

  static const Map<PaymentChannel, String> _sampleQrIds = {
    PaymentChannel.alipay: '334848383',
    PaymentChannel.wechat: 'Ebube23',
  };

  static const List<String> _holderNames = [
    'Alia Supplier',
    'Chen Wei Trading',
    'Amara Okafor',
    'Kwame Mensah',
    'Wanjiru Kamau',
    'Thabo Nkosi',
  ];

  static String _holderFor(String accountNumber) {
    final seed = accountNumber.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
    return _holderNames[seed % _holderNames.length];
  }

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
    final registered = _holderFor(channel == PaymentChannel.bank ? '${payout.code}$identifier' : identifier);
    final claimed = claimedName?.trim() ?? '';
    if (claimed.isEmpty) return ResolvedPayee(name: registered, isMatch: true);
    if (outcome == MockPayeeName.mismatch) {
      return ResolvedPayee(name: _otherThan(claimed, identifier), isMatch: false);
    }
    return ResolvedPayee(name: claimed, isMatch: true);
  }

  static String _otherThan(String claimed, String identifier) {
    for (var salt = 0; salt < _saltLimit; salt++) {
      final candidate = _holderFor('$identifier$salt');
      if (candidate != claimed) return candidate;
    }
    return _holderFor('$identifier$claimed');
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

  @override
  // TODO(api): GAPS S30 no endpoint decodes an Alipay or WeChat QR code into an id and holder name
  Future<ScannedQr> scanQr(PaymentChannel channel) async {
    await MockLatency.wait(MockCall.action);
    final id = _sampleQrIds[channel] ?? '';
    return ScannedQr(id: id, name: _holderFor(id));
  }
}
