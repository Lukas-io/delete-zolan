abstract final class StepUpCopy {
  static const String pinIncorrect = 'Your PIN is incorrect. Try again.';
  static const String pinLocked = 'Too many incorrect PIN attempts. You were signed out to protect your account.';
  static const String stepUpAgain = 'Enter your PIN again to confirm this transfer.';
  static const String methodUnavailable = 'This action needs a confirmation method this app does not support yet.';

  static const String processingTitle = 'Processing your transfer';
  static const String processingBody = 'We are confirming your transfer with the bank. This can take a moment.';
  static const String processingSubtitle = 'Processing, please wait';
  static const String previousStillProcessing = 'A previous transfer is still processing. Wait for it to finish.';
  static const String previewChanged = 'The amounts changed. Review the transfer again.';
  static const String payeeNotVerified = 'The recipient name could not be confirmed. Check the details.';
  static const String noticeBlocking = 'This transfer cannot continue right now.';
  static const String transferNotExecuted = 'The transfer did not go through. You were not charged.';
  static const String resumedApproved = 'Your earlier transfer went through.';

  static const String convertPinTitle = 'Enter your PIN to confirm';
  static const String convertPinSubtitle = 'Confirm this conversion with your PIN.';
  static const String convertProcessingTitle = 'Processing your conversion';
  static const String convertProcessingBody = 'We are confirming your conversion. This can take a moment.';

  static String rateLimited(int seconds) => 'Too many attempts. Try again in $seconds seconds.';

  static const String mockPreviewFirstPayment = 'This is your first payment to this recipient.';
  static const String mockPreviewNewDevice = 'Transfers from a new device may be held for review.';
  static const String mockTransferFailed = 'The transfer could not be completed.';
  static const String mockLimitExceeded = 'This transfer is above what you can send right now.';
  static const String mockInsufficientBalance = 'Insufficient balance for this transfer.';
  static const String mockConversionInsufficient = 'Insufficient balance for this conversion.';
  static const String mockChannelDisabled = 'This payment method is unavailable right now.';
  static const String mockPayeeUnresolved = 'We could not find this recipient.';
  static const String mockPreviewMissing = 'This transfer is no longer valid. Review it again.';
  static const String mockQuoteMissing = 'This rate is no longer valid. Get a new rate.';
  static const String mockKeyConflict = 'This request was already used for a different transfer.';
  static const String mockTimedOut = 'The request timed out.';
  static const String mockAmountInvalid = 'Enter an amount greater than zero.';
  static const String mockChooseRecipient = 'Choose who you are sending to.';
  static const String mockSameCurrency = 'Choose two different currencies.';
}
