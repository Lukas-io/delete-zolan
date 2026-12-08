import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/kyc/kyc_level.dart';

class KycState {
  const KycState({required this.tier, required this.status, this.levels = const []});

  final KycTier tier;
  final KycStatus status;
  final List<KycLevel> levels;

  bool get canMoveMoney => tier.canMoveMoney;

  bool get isComplete => tier == KycTier.tier3;

  bool get isInReview => status.isInReview;

  bool get hasFailed => status == KycStatus.failed;

  KycLevel? get nextLevel {
    for (final level in levels) {
      if (level.canStart) return level;
    }
    return null;
  }
}
