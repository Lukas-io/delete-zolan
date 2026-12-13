enum KycStatus {
  notSubmitted('NOT_SUBMITTED'),
  pending('PENDING'),
  created('CREATED'),
  processing('PROCESSING'),
  // TODO(api): GAPS F7, the names of the verified and failed tier 1 statuses are not recorded yet
  verified('VERIFIED'),
  failed('FAILED');

  const KycStatus(this.wire);

  final String wire;

  bool get isInReview => this == pending || this == created || this == processing;

  static KycStatus fromWire(String? value) {
    for (final status in values) {
      if (status.wire == value) return status;
    }
    return KycStatus.notSubmitted;
  }
}
