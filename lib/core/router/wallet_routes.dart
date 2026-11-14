abstract final class WalletRoutes {
  static const String wallets = '/wallets';
  static const String walletDetail = '/wallets/:currency';
  static const String getAccount = '/wallets/:currency/get-account';
  static const String accountDetails = '/wallets/:currency/account-details';
  static const String addMoney = '/add-money';
  static const String convert = '/convert';
  static const String convertSuccess = '/convert/success';

  static String walletDetailOf(String currencyCode) => '/wallets/:currency'.replaceFirst(':currency', currencyCode.toLowerCase());
  static String getAccountOf(String currencyCode) => '/wallets/:currency/get-account'.replaceFirst(':currency', currencyCode.toLowerCase());
  static String accountDetailsOf(String currencyCode) => '/wallets/:currency/account-details'.replaceFirst(':currency', currencyCode.toLowerCase());
}
