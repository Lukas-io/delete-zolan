import 'package:zolan/model/common/crypto_network.dart';
import 'package:zolan/model/common/money.dart';

class DepositInfo {
  const DepositInfo({
    required this.network,
    required this.networks,
    required this.address,
    required this.minimumDeposit,
    required this.feePercent,
    required this.rate,
    required this.maxSeconds,
  });

  final CryptoNetwork network;
  final List<CryptoNetwork> networks;
  final String address;
  final Money minimumDeposit;
  final int feePercent;
  final Money rate;
  final int maxSeconds;
}
