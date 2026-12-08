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
  static const String kybSubmitFailed = 'We could not submit your business for review. Try again.';
  static const String kybIncomplete = 'Complete every verification step before submitting.';
  static const String kybLocked = 'Your business details can not be changed while they are in review or verified.';
  static const String businessFieldsRequired = 'Fill in all required business details.';
  static const String businessEmailInvalid = 'Enter a valid business email address.';
  static const String addressRequired = 'Enter the business address and upload a proof of address.';
  static const String documentSlotUnknown = 'This document is not accepted.';
  static const String ownerInvalid = 'Enter the owner details, ownership must be between 25 and 100 percent.';
  static const String ownerNotFound = 'Owner not found.';
  static const String teamAddFailed = 'We could not add this team member. Try again.';
  static const String teamMemberInvalid = 'Enter a name, a valid email address and choose a role.';
  static const String teamEmailExists = 'A team member with this email already exists.';
  static const String teamMemberNotFound = 'Team member not found.';
  static const String teamOwnerLocked = 'The business owner can not be removed or blocked.';
}
