import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payment_format.dart';
import 'package:zolan/model/payment/payment_recipient.dart';
import 'package:zolan/model/transaction/transaction.dart';

// TODO(api): GAPS S94, mock only messages, the server sends its own
abstract final class MockMessages {
  static const String previewFirstPayment = 'This is your first payment to this recipient.';
  static const String previewNewDevice = 'Transfers from a new device may be held for review.';
  static const String transferFailed = 'The transfer could not be completed.';
  static const String limitExceeded = 'This transfer is above what you can send right now.';
  static const String walletInsufficient = 'Insufficient balance in this wallet.';
  static const String ngnAccountCreated = 'NGN bank account created';
  static const String transactionNotFound = 'Transaction not found.';
  static const String permissionsUnavailable = 'Permissions unavailable.';
  static const String firstNameEmpty = 'First name cannot be empty.';
  static const String businessVerified = 'Business verified';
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
  static const String accountTypeRequired = 'Choose an account type to request this account.';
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
  static const String checkHighlightedFields = 'Check the highlighted fields and try again.';
  static const String registrationNumberInvalid = 'Enter a valid registration number, at least 6 letters or digits.';
  static const String phoneInvalid = 'Enter a valid phone number.';
  static const String websiteInvalid = 'Enter a valid website address.';
  static const String postalCodeInvalid = 'Enter a valid postal code.';
  static const String fullNameInvalid = 'Enter the first and last name.';
  static const String firstNameRequired = 'Enter a first name.';
  static const String lastNameRequired = 'Enter a last name.';
  static const String teamOwnerLocked = 'The business owner can not be removed or blocked.';
  static const String kycSubmitFailed = 'We could not submit your details. Try again.';
  static const String kycLevelUnavailable = 'This verification level is not available right now.';
  static const String kycIncomplete = 'Some required details are missing.';
  static const String kycNinInvalid = 'A NIN is exactly 11 digits.';
  static const String kycRejectionReason = 'The details did not match our records.';
  static const String loginFieldsRequired = 'Enter your email or phone number and password.';
  static const String loginIncorrect = 'Incorrect email or password. Please try again.';
  static const String loginCodeInvalid = 'Invalid code. Please try again.';
  static const String emailExists = 'An account with this email already exists.';
  static const String otpDestinationInvalid = 'We could not send a code to this destination.';
  static const String pinWeak = 'Choose a PIN that is harder to guess.';
  static const String emailInvalid = 'Enter a valid email address.';
  static const String resetCodeInvalid = 'That code is invalid or has expired.';
  static const String currentPasswordIncorrect = 'Your current password is incorrect.';
  static const String currentPinIncorrect = 'Your current PIN is incorrect.';
  static const String weakPassword = 'Password does not meet the requirements.';
  static const String twoFactorCodeIncorrect = 'That code is incorrect. Check your authenticator app and try again.';
  static const String nextOfKinEmailInvalid = 'Enter a valid email address.';
  static const String nextOfKinPhoneInvalid = 'Enter a valid phone number.';
  static const String recipientNameRequired = 'Recipient name is required.';
  static const String recipientDuplicate = 'This recipient is already saved.';
  static const String recipientNotFound = 'Recipient not found.';

  static String ownershipRange(num min, num max) => 'Ownership must be between $min and $max percent.';

  static String pinLength(int length) => 'Your PIN must be $length digits.';

  static const String stepUpStepUpAgain = 'Enter your PIN again to confirm this transfer.';
  static const String stepUpPinIncorrect = 'Your PIN is incorrect. Try again.';
  static const String securityAddressMismatch =
      'This address does not match its network, so it is hidden. Contact support.';
  static const String accountReasonNoLongerNeeded = 'I no longer need this account.';
  static const String accountReasonSwitching = "I'm switching to another service.";
  static const String accountReasonMistake = 'I created this account by mistake.';
  static const String accountReasonNotSatisfied = "I'm not satisfied with the service.";
  static const String accountReasonTrouble = "I'm having trouble using the app.";
  static const String accountReasonOthers = 'Others';
  static const String paymentSafetyCnyWalletInvalid = 'Check this ID. It does not look right.';
  static const String paymentSafetyNubanInvalid = 'An account number is exactly 10 digits.';
  static const String paymentSafetyCnyAccountInvalid = 'A bank account number is 12 to 19 digits.';
  static const String paymentIndividual = 'Individual';
  static const String paymentCorporate = 'Corporate';
  static const String paymentSavings = 'Savings';
  static const String paymentChecking = 'Checking';
  static const String paymentCurrent = 'Current';
  static const String paymentAch = 'ACH';
  static const String paymentWireTransfer = 'Wire transfer';
  static const String withdrawAccountExists = 'This bank account is already saved.';
  static const String deviceCannotRemoveCurrent = 'You cannot remove the device you are using.';
  static const String deviceNotFound = 'This device is no longer on your account.';
  static const String devicePinLocked = 'Too many incorrect PIN attempts. Try again later.';
  static const String devicePinIncorrect = 'Your PIN is incorrect.';
  static const String debugMaintenanceMessage = 'Zolan is down for maintenance. Try again shortly.';
  static const String debugUpgradeRequired = 'Update the app to continue.';
  static const String sessionPinIncorrect = 'Your PIN is incorrect.';
  static const String sessionBusinessDetailsIncomplete = 'Complete your business details to continue.';
  static const String sessionPinLocked =
      'Too many incorrect PIN attempts. You were signed out to protect your account.';

  static const String debugSessionExpired = 'Your session has expired. Log in again.';
  static const String debugSessionRevoked = 'You were signed out because your account was used on another device.';
  static const String debugAccountSuspended = 'Your account is suspended. Contact support.';
  static const String debugSomethingWentWrong = 'Something went wrong';

  static String errorMessageFor(ZlErrorCode code) => switch (code) {
    ZlErrorCode.sessionExpired => debugSessionExpired,
    ZlErrorCode.sessionRevoked => debugSessionRevoked,
    ZlErrorCode.accountSuspended => debugAccountSuspended,
    ZlErrorCode.maintenance => debugMaintenanceMessage,
    ZlErrorCode.upgradeRequired => debugUpgradeRequired,
    _ => debugSomethingWentWrong,
  };

  static String transactionNotification(TransactionRecord record) => switch (record.type) {
    TransactionType.deposit => 'Deposit from ${record.counterparty}',
    TransactionType.withdrawal => 'Withdrawal to ${record.counterparty}',
    TransactionType.transfer => 'Sent to ${record.counterparty}',
    TransactionType.payment => 'Payment to ${record.counterparty}',
    TransactionType.conversion => _conversionNotification(record),
  };

  static String _conversionNotification(TransactionRecord record) {
    final target = record.counterAmount?.currency.code;
    if (target == null) return 'Currency conversion';
    return '${record.amount.currency.code} to $target';
  }

  static String recipientNote(PaymentRecipient recipient) {
    final holder = recipient.isBank ? (recipient.bankName ?? '') : _channelName(recipient.channel);
    return PaymentFormat.pair(holder, recipient.identifier);
  }

  static String _channelName(PaymentChannel channel) => switch (channel) {
    PaymentChannel.wechat => 'WeChat',
    PaymentChannel.alipay => 'Alipay',
    PaymentChannel.bank => 'Bank transfer',
    PaymentChannel.crypto => 'Crypto wallet',
  };
}
