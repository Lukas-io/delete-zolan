class WithdrawTerms {
  const WithdrawTerms({required this.minBusinessDays, required this.maxBusinessDays, this.isSufficient = true});

  final int minBusinessDays;
  final int maxBusinessDays;
  final bool isSufficient;
}
