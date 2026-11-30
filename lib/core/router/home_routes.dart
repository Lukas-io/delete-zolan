import 'package:zolan/core/router/zl_path.dart';

abstract final class HomeRoutes {
  static const String home = '/home';
  static const String notifications = '/notifications';
  static const String kyc = '/kyc';
  static const String kycQuestions = '/kyc/questions';
  static const String rewards = '/rewards';
  static const String transactions = '/transactions';
  static const String transactionDetail = '/transactions/:id';

  static String transactionDetailOf(String id) => ZlPath.of(transactionDetail, {'id': id});
}
