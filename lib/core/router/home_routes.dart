import 'package:zolan/core/router/zl_path.dart';
import 'package:zolan/model/kyc/kyc_level.dart';

abstract final class HomeRoutes {
  static const String home = '/home';
  static const String notifications = '/notifications';
  static const String kyc = '/kyc';
  static const String kycLevel = '/kyc/:level';
  static const String rewards = '/rewards';
  static const String transactions = '/transactions';
  static const String transactionDetail = '/transactions/:id';

  static String kycLevelOf(KycLevelKind kind) => ZlPath.of(kycLevel, {'level': kind.slug});

  static String transactionDetailOf(String id) => ZlPath.of(transactionDetail, {'id': id});
}
