import 'package:zolan/model/referral/referral.dart';

abstract interface class ReferralRepository {
  Future<ReferralSummary> summary();
}
