abstract final class HomeRoutes {
  static const String home = '/home';
  static const String notifications = '/notifications';
  static const String kyc = '/kyc';
  static const String transactions = '/transactions';
  static const String transactionDetail = '/transactions/:id';

  static String transactionDetailOf(String id) => '/transactions/:id'.replaceFirst(':id', id);
}
