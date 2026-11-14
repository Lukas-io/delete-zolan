enum KycStatus {
  unverified('Not verified'),
  pending('Pending review'),
  verified('Verified');

  const KycStatus(this.label);

  final String label;

  bool get isVerified => this == KycStatus.verified;

  static KycStatus fromCode(String? code) {
    return KycStatus.values.firstWhere(
      (status) => status.name == code,
      orElse: () => KycStatus.unverified,
    );
  }
}
