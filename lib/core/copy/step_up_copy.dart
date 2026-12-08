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
  static const String addBankAccountPinSubtitle = 'Confirm this bank account with your PIN.';
  static const String convertProcessingTitle = 'Processing your conversion';
  static const String convertProcessingBody = 'We are confirming your conversion. This can take a moment.';

  static String rateLimited(int seconds) => 'Too many attempts. Try again in $seconds seconds.';
}
