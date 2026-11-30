import 'package:zolan/core/router/zl_path.dart';

abstract final class PaymentRoutes {
  static const String payment = '/payment';
  static const String recipient = '/payment/:channel/recipient';
  static const String currency = '/payment/:channel/currency';
  static const String recipientDetails = '/payment/:channel/details';
  static const String amount = '/payment/:channel/amount';
  static const String review = '/payment/:channel/review';
  static const String pin = '/payment/:channel/pin';
  static const String success = '/payment/:channel/success';
  static const String failed = '/payment/:channel/failed';

  static String recipientOf(String channelCode) => _of(recipient, channelCode);
  static String currencyOf(String channelCode) => _of(currency, channelCode);
  static String recipientDetailsOf(String channelCode) => _of(recipientDetails, channelCode);
  static String amountOf(String channelCode) => _of(amount, channelCode);
  static String reviewOf(String channelCode) => _of(review, channelCode);
  static String pinOf(String channelCode) => _of(pin, channelCode);
  static String successOf(String channelCode) => _of(success, channelCode);
  static String failedOf(String channelCode) => _of(failed, channelCode);

  static String _of(String pattern, String channelCode) => ZlPath.of(pattern, {'channel': ZlPath.code(channelCode)});
}
