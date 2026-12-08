class RateDefaults {
  const RateDefaults({
    required this.payCode,
    required this.fallbackPayCode,
    required this.recentLimit,
    required this.recentCodes,
  });

  final String payCode;
  final String fallbackPayCode;
  final int recentLimit;
  final List<String> recentCodes;
}
