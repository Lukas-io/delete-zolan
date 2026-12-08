import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';

class ConversionQuote {
  const ConversionQuote({
    required this.quoteId,
    required this.from,
    required this.to,
    required this.fromAmount,
    required this.feeAmount,
    required this.totalAmount,
    required this.netFromAmount,
    required this.toAmount,
    required this.rate,
    required this.expiresAt,
    required this.isSufficient,
  });

  final String quoteId;
  final Currency from;
  final Currency to;
  final Money fromAmount;
  final Money feeAmount;
  final Money totalAmount;
  final Money netFromAmount;
  final Money toAmount;
  final double rate;
  final DateTime expiresAt;
  final bool isSufficient;

  bool get isExpired => !DateTime.now().isBefore(expiresAt);

  Duration get remaining {
    final left = expiresAt.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }
}
