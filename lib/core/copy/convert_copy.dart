abstract final class ConvertCopy {
  static const String amountToConvert = "Amount we'll convert";
  static const String amountToReceive = 'Amount you will receive';
  static const String todaysRate = "Today's rate";
  static const String noRate = '-';
  static const String fees = 'Fees';
  static const String amountWeSend = "Amount we'll send";
  static const String insufficientBalance = 'Insufficient balance';
  static const String rateValidUntil = 'Rate valid until';
  static const String successTitle = 'Conversion successful';

  static const String successBodyPlain = 'Your money has been converted and is now in your wallet.';

  static String balanceLine(String amount) => 'Balance: $amount';

  static String successBody(String from, String to) => 'You converted $from to $to. The money is now in your wallet.';
}
