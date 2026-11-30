enum KycTier {
  none('NONE'),
  tier1('TIER_1'),
  tier2('TIER_2'),
  tier3('TIER_3');

  const KycTier(this.wire);

  final String wire;

  bool get canMoveMoney => this != KycTier.none;

  static KycTier fromWire(String? value) {
    for (final tier in values) {
      if (tier.wire == value) return tier;
    }
    return KycTier.none;
  }
}
