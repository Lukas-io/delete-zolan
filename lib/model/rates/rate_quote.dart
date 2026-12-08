enum RateSide { pay, receive }

class RateQuote {
  const RateQuote({required this.payAmount, required this.receiveAmount, required this.fee, required this.net});

  final double payAmount;
  final double receiveAmount;
  final double fee;
  final double net;
}
