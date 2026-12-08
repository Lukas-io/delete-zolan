abstract final class WithdrawCopy {
  static const String title = 'Withdraw';
  static const String bankTransfer = 'Bank Transfer';
  static const String selectAccountTitle = 'Select bank account';
  static const String noAccountTitle = 'No bank account';
  static const String noAccountBody = "You haven't added a bank account";
  static const String addAccount = 'Add bank account';
  static const String addAccountTitle = 'Add your bank account';
  static const String accountNumber = 'Account Number';
  static const String accountNumberPlaceholder = 'Account Number';
  static const String bankName = 'Bank name';
  static const String bankPlaceholder = 'Select bank name';
  static const String accountName = 'Account Name';
  static const String accountNamePlaceholder = 'Account Name';
  static const String selectBankTitle = 'Select bank';
  static const String searchBank = 'Search bank';
  static const String amount = 'Amount';
  static const String to = 'To';
  static const String arrives = 'Arrives';
  static const String withdraw = 'Withdraw';
  static const String pinSubtitle = 'Confirm this withdrawal with your PIN.';
  static const String successTitle = 'Transfer successful!';
  static const String shareReceipt = 'Share receipt';
  static const String processingTitle = 'Processing your withdrawal';
  static const String processingBody = 'We are confirming your withdrawal with the bank. This can take a moment.';
  static const String accountExists = 'This bank account is already saved.';
  static const String accountsFailed = 'We could not load your bank accounts';
  static const String banksFailed = 'We could not load the list of banks';
  static const String addFailed = 'We could not save this bank account';
  static const String withdrawFailed = 'We could not complete this withdrawal';

  static const String successBodyPlain = 'You have withdrawn your money to your bank account.';

  static String arrivesValue(int minDays, int maxDays) => 'In $minDays-$maxDays business days';

  static String nameNote(String fullName) =>
      'Only add account with the full name $fullName any other account will be flagged.';

  static String successBody(String amount, String bank, String lastDigits) =>
      'You have withdrawn $amount to your $bank account ending $lastDigits.';
}
