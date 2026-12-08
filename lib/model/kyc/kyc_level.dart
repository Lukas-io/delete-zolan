enum KycLevelKind {
  identity('identity'),
  address('address'),
  dueDiligence('due-diligence');

  const KycLevelKind(this.slug);

  final String slug;

  static KycLevelKind? fromSlug(String? value) {
    for (final kind in values) {
      if (kind.slug == value) return kind;
    }
    return null;
  }
}

enum KycLevelStatus { locked, notStarted, inReview, approved, rejected }

class KycLevel {
  const KycLevel({required this.kind, required this.status, this.rejectionReason});

  final KycLevelKind kind;
  final KycLevelStatus status;
  final String? rejectionReason;

  bool get canStart => status == KycLevelStatus.notStarted || status == KycLevelStatus.rejected;
}
