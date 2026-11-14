import 'package:zolan/core/copy/copy.dart';
import 'package:zolan/model/common/payment_channel.dart';

abstract final class PaymentCopy {
  static const String homeTitle = 'Payment';
  static const String bankTitle = 'Bank Account';
  static const String bankBody =
      "Send money directly to your recipient's bank account.";
  static const String alipayTitle = 'Alipay';
  static const String alipayBody =
      'Send funds to your Alipay using an Alipay ID or QR Code.';
  static const String wechatTitle = 'WeChat';
  static const String wechatBody =
      'Send funds to your WeChat using an ID(username) or a QR Code.';

  static const String recipientTitle = 'Who are you sending to?';
  static const String searchPlaceholder = Copy.search;
  static const String noRecipientTitle = 'No recipient';
  static const String noRecipientBody = 'Your recipient will appear here';
  static const String sendToNewRecipient = 'Send to new recipient';
  static const String allCurrencies = 'All';
  static const String allRecipients = 'All recipients';
  static const String moreTitle = 'More';
  static const String removeRecipientTitle = 'Remove recipient';
  static const String removeRecipientBody = 'Permanently remove this recipient';

  static const String currencyTitle = 'Select their currency';
  static const String popularCurrency = 'Popular Currency';
  static const String noCurrencyTitle = 'No currency found';
  static const String noCurrencyBody = 'Try a different name or code';

  static const String detailsTitle = 'Enter the recipient account details';
  static const String recipientCountry = 'Recipient country';
  static const String bankName = 'Bank name';
  static const String bankPlaceholder = 'Select bank name';
  static const String noMatches = 'No matches found';
  static const String selectBankTitle = 'Select bank name';
  static const String accountType = 'Account type';
  static const String accountTypePlaceholder = 'Select account type';
  static const String selectAccountTypeTitle = 'Select account type';
  static const String savings = 'Savings';
  static const String checking = 'Checking';
  static const String accountNumber = 'Account number';
  static const String accountNumberPlaceholder = 'Account number';
  static const String accountName = 'Account name';
  static const String accountNamePlaceholder = 'Account name';
  static const String alipayIdLabel =
      'Alipay ID (Phone number or email linked to Alipay)';
  static const String alipayIdPlaceholder = 'Alipay ID';
  static const String wechatIdLabel = 'WeChat ID (@username)';
  static const String wechatIdPlaceholder = 'WeChat ID';
  static const String or = 'or';
  static const String uploadQr = 'Upload QR Code';
  static const String uploadQrHint = 'PDF, JPEG, or PNG less than 5MB';
  static const String saveBeneficiary = 'Save beneficiary';
  static const String continueLabel = Copy.continueLabel;

  static const String amountTitle = 'Amount to Send';
  static const String todaysRate = "Today's rate";
  static const String fees = 'Fees';
  static const String amountWeSend = "Amount we'll send";
  static const String insufficientBalance = 'Insufficient balance';
  static const String selectBalanceTitle = 'Select Balance';

  static const String reviewTitle = 'Review Transaction';
  static const String amountToSend = 'Amount to send';
  static const String paymentMethod = 'Payment method';
  static const String descriptionLabel = 'Description';
  static const String descriptionPlaceholder = 'Enter description';
  static const String send = 'Send';

  static const String pinTitle = 'Enter your PIN to approve transaction';

  static const String successTitle = 'Transfer successful!';
  static const String successBody =
      "Your money has been sent successfully to the recipient's bank account.";
  static const String submittedTitle = 'Transfer submitted';
  static const String done = Copy.done;
  static const String shareReceipt = 'Share receipt';
  static const String failedTitle = 'Transaction failed';
  static const String failedBody =
      "We couldn't complete your transfer. Please try again.";
  static const String tryAgain = Copy.tryAgain;

  static String balance(String amount) => 'Balance:$amount';

  static String recipientGets(String name) => '$name gets';

  static String submittedBody(PaymentChannel channel) {
    return "Your funds are on their way to the recipient's ${reviewMethod(channel)} account.";
  }

  static String channelTitle(PaymentChannel channel) {
    return switch (channel) {
      PaymentChannel.bank => bankTitle,
      PaymentChannel.alipay => alipayTitle,
      PaymentChannel.wechat => wechatTitle,
      PaymentChannel.crypto => PaymentChannel.crypto.label,
    };
  }

  static String channelBody(PaymentChannel channel) {
    return switch (channel) {
      PaymentChannel.bank => bankBody,
      PaymentChannel.alipay => alipayBody,
      PaymentChannel.wechat => wechatBody,
      PaymentChannel.crypto => '',
    };
  }

  static String idLabel(PaymentChannel channel) =>
      channel == PaymentChannel.wechat ? wechatIdLabel : alipayIdLabel;

  static String idPlaceholder(PaymentChannel channel) {
    return channel == PaymentChannel.wechat
        ? wechatIdPlaceholder
        : alipayIdPlaceholder;
  }

  static String reviewIdLabel(PaymentChannel channel) =>
      channel == PaymentChannel.wechat ? 'WeChat ID' : 'Alipay ID';

  static String reviewMethod(PaymentChannel channel) =>
      channel == PaymentChannel.wechat ? 'WeChat' : channel.label;
}
