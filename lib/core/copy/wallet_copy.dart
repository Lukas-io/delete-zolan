import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';

abstract final class WalletCopy {
  static const String walletsTitle = 'Wallets';
  static const String cash = 'Cash';
  static const String stablecoin = 'Stablecoin';
  static const String send = 'Send';
  static const String add = 'Add';
  static const String convert = 'Convert';
  static const String transactions = 'Transactions';
  static const String getAddress = 'Get address';
  static const String loadFailed = 'We could not load your wallets';

  static String balanceOf(Currency currency) => '${currency.code} Balance';

  static String walletName(Currency currency) => switch (currency) {
    Currency.ngn => 'Nigeria Naira',
    Currency.usd => 'United States Dollar',
    Currency.eur => 'Euro',
    Currency.gbp => 'British Pound',
    Currency.usdt => 'USDT',
    Currency.usdc => 'USDC',
  };

  static const String selectType = 'Select Type';

  static String walletTitle(Currency currency) => switch (currency) {
    Currency.ngn => 'Naira account',
    Currency.usdt || Currency.usdc => currency.code,
    _ => '${currency.code} account',
  };

  static const String maintenanceFee = 'Maintenance Fee';
  static const String comingSoon = 'Coming soon';

  static String requestAccountButton(Currency currency) => 'Request ${currency.code} account';

  static String requestWalletButton(Currency currency) => 'Get ${currency.code} Wallet';

  static String maintenanceFeeValue(Money fee) => '${ZlFormat.symbolAmount(fee)} monthly';

  static String feeRangeValue(double min, double max) => '${ZlFormat.wholeOrFraction(min)}%-${ZlFormat.wholeOrFraction(max)}%';
  static const String accountCreatedTitle = 'Success';
  static const String verify = 'Verify';

  static String requestAccountTitle(Currency currency) => 'Request for ${currency.code} account';

  static String requestAccountBody(Currency currency) =>
      'Get paid in ${currency.code} directly to a dedicated ${currency.code} bank account.';

  static String requestWalletBody(Currency currency) => 'Open a ${currency.code} wallet to start receiving ${currency.code}';

  static String accountCreatedBody(Currency currency) =>
      'Your ${currency.code} bank account has been created. You can now view your account details to receive money';

  static String addressCreatedBody(Currency currency) =>
      'Your address is ready. View your account details to receive ${currency.code}.';

  static const String withdraw = 'Withdraw';
  static const String doThisLater = 'Do this later';

  static String accountDetailsTitle(Currency currency) => '${currency.code} Account details';

  static const String accountNumber = 'Account number';
  static const String accountType = 'Account type';
  static const String accountTypeChecking = 'Checking';
  static const String bankName = 'Bank name';
  static const String bankAddress = 'Bank address';
  static const String bankAddressValue = '383 Havery Road, AO 3421';
  static const String accountName = 'Account name';
  static const String achRouting = 'ACH Routing';
  static const String swiftCode = 'SWIFT Code';
  static const String ibanCode = 'IBAN Code';
  static const String walletAddress = 'Wallet address';
  static const String shareDetails = 'Share details';
  static const String network = 'Network';
  static const String accountNumberCopied = 'Account number copied';
  static const String addressCopied = 'Address copied';

  static String copied(String label) => '$label copied';

  static String shareMessage(Currency currency, String details) => '${currency.code} account details\n$details';

  static const String addMoneyTitle = 'Add Money';
  static const String bankTransfer = 'Bank Transfer';
  static const String iHavePaid = 'I have paid';
  static const String kycIncompleteTitle = 'Your KYC is Incomplete';
  static const String kycIncompleteBody = 'In order to proceed, we need you to complete our kyc process';
  static const String selectNetwork = 'Select Network';
  static const String copyAddress = 'Copy address';
  static const String minimumDeposit = 'Minimum deposit';
  static const String transactionFee = 'Transaction fee';
  static const String rate = 'Rate';
  static const String duration = 'Duration';

  static String feeValue(int percent) => '$percent%';

  static String durationValue(int seconds) => '<$seconds seconds';

  static String addAddressTitle(Currency currency) => 'Add ${currency.code}';

  static String rateValue(Currency currency, String value) => '1 ${currency.code} = $value';

  static const String conversionFailed = 'We could not complete this conversion';
  static const String quoteFailed = 'We could not get a rate right now';
}
