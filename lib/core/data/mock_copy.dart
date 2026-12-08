// TODO(api): mock only messages, the server sends its own
abstract final class MockCopy {
  static const String previewFirstPayment = 'This is your first payment to this recipient.';
  static const String previewNewDevice = 'Transfers from a new device may be held for review.';
  static const String transferFailed = 'The transfer could not be completed.';
  static const String limitExceeded = 'This transfer is above what you can send right now.';
  static const String insufficientBalance = 'Insufficient balance for this transfer.';
  static const String conversionInsufficient = 'Insufficient balance for this conversion.';
  static const String channelDisabled = 'This payment method is unavailable right now.';
  static const String payeeUnresolved = 'We could not find this recipient.';
  static const String previewMissing = 'This transfer is no longer valid. Review it again.';
  static const String quoteMissing = 'This rate is no longer valid. Get a new rate.';
  static const String keyConflict = 'This request was already used for a different transfer.';
  static const String timedOut = 'The request timed out.';
  static const String amountInvalid = 'Enter an amount greater than zero.';
  static const String chooseRecipient = 'Choose who you are sending to.';
  static const String sameCurrency = 'Choose two different currencies.';
  static const String virtualAccountTierRequired = 'Complete Tier 1 verification before requesting a virtual account.';
  static const String provisionTierRequired = 'KYC verification required to provision accounts';
  static const String consentRequired = 'Invalid input: expected true';
  static const String kycSubmitFailed = 'We could not submit your details. Try again.';
  static const String kycLevelUnavailable = 'This verification level is not available right now.';
  static const String kycIncomplete = 'Some required details are missing.';
  static const String kycNinInvalid = 'A NIN is exactly 11 digits.';
  static const String kycRejectionReason = 'The details did not match our records.';
}
