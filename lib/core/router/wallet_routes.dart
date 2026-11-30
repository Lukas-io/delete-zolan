import 'package:zolan/core/router/zl_path.dart';

abstract final class WalletRoutes {
  static const String wallets = '/wallets';
  static const String walletDetail = '/wallets/:currency';
  static const String getAccount = '/wallets/:currency/get-account';
  static const String accountDetails = '/wallets/:currency/account-details';
  static const String walletAddress = '/wallets/:currency/address';
  static const String addMoney = '/add-money';
  static const String convert = '/convert';
  static const String convertSuccess = '/convert/success';

  static const String currencyParam = 'currency';

  static String walletDetailOf(String currencyCode) => _of(walletDetail, currencyCode);
  static String getAccountOf(String currencyCode) => _of(getAccount, currencyCode);
  static String accountDetailsOf(String currencyCode) => _of(accountDetails, currencyCode);

  static String walletAddressOf(String currencyCode) => _of(walletAddress, currencyCode);

  static String addMoneyOf({String? currencyCode}) => _withCurrency(addMoney, currencyCode);
  static String convertOf({String? currencyCode}) => _withCurrency(convert, currencyCode);

  static String _of(String pattern, String currencyCode) =>
      ZlPath.of(pattern, {currencyParam: ZlPath.code(currencyCode)});

  static String _withCurrency(String path, String? currencyCode) =>
      ZlPath.withQuery(path, {currencyParam: currencyCode == null ? null : ZlPath.code(currencyCode)});
}
