import 'package:zolan/model/common/money.dart';

class AccountTerms {
  const AccountTerms({
    this.types = const [],
    this.maintenanceFee,
    this.minFeePercent,
    this.maxFeePercent,
    this.isAvailable = true,
  });

  final List<String> types;
  final Money? maintenanceFee;
  final double? minFeePercent;
  final double? maxFeePercent;
  final bool isAvailable;

  bool get hasTypes => types.isNotEmpty;

  bool get hasFees => maintenanceFee != null && minFeePercent != null && maxFeePercent != null;
}
