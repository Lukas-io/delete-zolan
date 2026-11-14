import 'package:zolan/model/account/kyc_status.dart';

enum VerificationKind { id, bvn, address }

enum VerificationStatus { notVerified, inReview, done }

class VerificationItem {
  const VerificationItem({required this.kind, required this.status});

  final VerificationKind kind;
  final VerificationStatus status;

  bool get isDone => status == VerificationStatus.done;

  static List<VerificationItem> fromKyc(KycStatus kyc) {
    final (id, bvn, address) = switch (kyc) {
      KycStatus.unverified => (VerificationStatus.notVerified, VerificationStatus.notVerified, VerificationStatus.notVerified),
      KycStatus.pending => (VerificationStatus.inReview, VerificationStatus.inReview, VerificationStatus.notVerified),
      KycStatus.verified => (VerificationStatus.done, VerificationStatus.done, VerificationStatus.inReview),
    };
    return [
      VerificationItem(kind: VerificationKind.id, status: id),
      VerificationItem(kind: VerificationKind.bvn, status: bvn),
      VerificationItem(kind: VerificationKind.address, status: address),
    ];
  }
}
