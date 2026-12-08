import 'package:zolan/model/common/payment_channel.dart';

class MockChannelFee {
  const MockChannelFee({required this.percentage, required this.minimumUsd});

  final double percentage;
  final double minimumUsd;
}

abstract final class MockWalletPolicy {
  static const double conversionFeeRate = 0.005;
  static const double minimumDepositUsd = 5;
  static const int depositMaxSeconds = 10;
  static const int mockNgnDeposit = 50000;
  static const int mockDeposit = 100;
  static const double usdMaintenanceFee = 2;
  static const double usdMinFeePercent = 0.5;
  static const double usdMaxFeePercent = 1;
  static const List<String> usdAccountTypes = ['ACH', 'Wire transfer'];

  static const Map<PaymentChannel, MockChannelFee> channelFees = {
    PaymentChannel.bank: MockChannelFee(percentage: 0.005, minimumUsd: 0.10),
    PaymentChannel.alipay: MockChannelFee(percentage: 0.008, minimumUsd: 0.50),
    PaymentChannel.wechat: MockChannelFee(percentage: 0.008, minimumUsd: 0.50),
    PaymentChannel.crypto: MockChannelFee(percentage: 0.002, minimumUsd: 0.25),
  };

  static const Map<PaymentChannel, String> depositSources = {
    PaymentChannel.bank: 'Bank transfer',
    PaymentChannel.alipay: 'Alipay',
    PaymentChannel.wechat: 'WeChat Pay',
    PaymentChannel.crypto: 'External wallet',
  };
}
