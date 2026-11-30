import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';

class KycState {
  const KycState({
    required this.tier,
    required this.status,
    this.canStart = true,
    this.canRetry = false,
    this.referenceId,
  });

  final KycTier tier;
  final KycStatus status;
  final bool canStart;
  final bool canRetry;
  final String? referenceId;

  bool get canMoveMoney => tier.canMoveMoney;

  bool get isInReview => !canMoveMoney && status.isInReview;

  bool get hasFailed => !canMoveMoney && status == KycStatus.failed;
}
