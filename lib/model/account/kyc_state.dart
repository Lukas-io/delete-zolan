import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/model/account/kyc_flags.dart';

class KycState {
  const KycState({required this.tier, required this.status, required this.flags, this.levels = const []});

  final KycTier tier;
  final KycStatus status;
  final KycFlags flags;
  final List<KycLevel> levels;

  bool get canMoveMoney => flags.canMoveMoney;

  bool get isComplete => flags.isComplete;

  bool get showsVerifyCard => flags.showsVerifyCard;

  bool get isInReview => status.isInReview;

  bool get hasFailed => status == KycStatus.failed;

  KycLevel? get nextLevel {
    for (final level in levels) {
      if (level.canStart) return level;
    }
    return null;
  }
}
