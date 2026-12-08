abstract final class RatesCopy {
  static const String title = 'Rates';
  static const String all = 'All';
  static const String global = 'Global';
  static const String africa = 'Africa';
  static const String asia = 'Asia';

  static const String recipientsGet = 'Recipients gets';
  static const String youPay = 'You pay';
  static const String payout = 'Payout';
  static const String payoutPlaceholder = 'Select';
  static const String todaysRate = "Today's rate";
  static const String fees = 'Fees';
  static const String amountWeSend = "Amount we'll send";
  static const String sendMoney = 'Send Money';

  static const String sendToWhichCurrency = 'Send to which currency?';
  static const String searchPlaceholder = 'Search by country or currency';
  static const String recent = 'Recent';

  static String waitlistTitle(String country) => 'Payouts to $country are coming soon';
  static String waitlistBody(String code) =>
      "Join the waitlist and we'll tell you the day $code payouts go live. Telling us what you'd send helps us open it sooner.";
  static const String waitlistButton = "Notify me when it's live";
  static const String waitlistJoined = "You're on the waitlist";

  static String pair(String pay, String receive) => '$pay/$receive';

  static String rateLine(String receiveSymbol, String paySymbol, String rate) => '${receiveSymbol}1 = $paySymbol$rate';
}
