import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/kyc_tier.dart';

enum VerificationKind { id, bvn, address }

enum VerificationStatus { notVerified, inReview, done }

class VerificationItem {
  const VerificationItem({required this.kind, required this.status});

  final VerificationKind kind;
  final VerificationStatus status;

  bool get isDone => status == VerificationStatus.done;

  static List<VerificationItem> fromKyc(KycState kyc) {
    final identity = kyc.canMoveMoney
        ? VerificationStatus.done
        : kyc.isInReview
        ? VerificationStatus.inReview
        : VerificationStatus.notVerified;
    final address = kyc.tier.index >= KycTier.tier2.index ? VerificationStatus.done : VerificationStatus.notVerified;
    return [
      VerificationItem(kind: VerificationKind.id, status: identity),
      VerificationItem(kind: VerificationKind.bvn, status: identity),
      VerificationItem(kind: VerificationKind.address, status: address),
    ];
  }
}
