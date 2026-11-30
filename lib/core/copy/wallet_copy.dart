import 'package:zolan/model/common/currency.dart';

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

  static const String requestAccountButton = 'Get account details';
  static const String accountCreatedTitle = 'Success';
  static const String bvnTitle = 'Enter your BVN';
  static const String bvnBody =
      'We need your BVN to create your account. Dial *565*0# on your registered number to get your BVN';
  static const String bvnLabel = 'BVN';
  static const String bvnPlaceholder = 'BVN';
  static const String verify = 'Verify';

  static String requestAccountTitle(Currency currency) => 'Request for ${currency.code} account';

  static String requestAccountBody(Currency currency) =>
      'Get started with ${currency == Currency.eur ? 'an' : 'a'} ${currency.code} account for seamless transactions.';

  static String accountCreatedBody(Currency currency) =>
      'Your ${currency.code} bank account has been created. You can now view your account details to receive money';

  static String addressCreatedBody(Currency currency) =>
      'Your address is ready. View your account details to receive ${currency.code}.';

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
  static const String kycIncompleteTitle = 'Your KYC is Incomplete';
  static const String kycIncompleteBody = 'In order to proceed, we need you to complete our kyc process';
  static const String selectNetwork = 'Select Network';
  static const String copyAddress = 'Copy address';
  static const String minimumDeposit = 'Minimum deposit';
  static const String transactionFee = 'Transaction fee';
  static const String rate = 'Rate';
  static const String duration = 'Duration';
  static const String minimumDepositValue = r'$5';
  static const String transactionFeeValue = '0%';
  static const String durationValue = '<10 seconds';

  static String addAddressTitle(Currency currency) => 'Add ${currency.code}';

  static String rateValue(Currency currency) => '1 ${currency.code} = \$1.00';

  static const String amountToConvert = "Amount we'll convert";
  static const String amountToReceive = 'Amount you will receive';
  static const String todaysRate = "Today's rate";
  static const String noRate = '-';
  static const String fees = 'Fees';
  static const String amountWeSend = "Amount we'll send";
  static const String insufficientBalance = 'Insufficient balance';
  static const String conversionFailed = 'We could not complete this conversion';
  static const String quoteFailed = 'We could not get a rate right now';
  static const String convertSuccessTitle = 'Conversion successful';
  static const String convertSuccessBody = 'Your money has been converted and is now in your wallet.';

  static String balanceLine(String amount) => 'Balance: $amount';
}
