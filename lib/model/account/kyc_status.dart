enum KycStatus {
  notSubmitted('NOT_SUBMITTED', 'Not verified'),
  pending('PENDING', 'Pending review'),
  created('CREATED', 'Pending review'),
  processing('PROCESSING', 'Pending review'),
  // TODO(api): the names of the verified and failed tier 1 statuses are not recorded yet
  verified('VERIFIED', 'Verified'),
  failed('FAILED', 'Verification failed');

  const KycStatus(this.wire, this.label);

  final String wire;
  final String label;

  bool get isInReview => this == pending || this == created || this == processing;

  static KycStatus fromWire(String? value) {
    for (final status in values) {
      if (status.wire == value) return status;
    }
    return KycStatus.notSubmitted;
  }
}
