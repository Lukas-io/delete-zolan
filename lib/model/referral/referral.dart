import 'package:zolan/model/common/money.dart';

class Referral {
  const Referral({required this.id, required this.name, required this.joinedAt, required this.reward});

  final String id;
  final String name;
  final DateTime joinedAt;
  final Money reward;
}

class ReferralSummary {
  const ReferralSummary({
    required this.code,
    required this.link,
    required this.earnings,
    required this.maxReward,
    required this.referrals,
  });

  final String code;
  final String link;
  final Money earnings;
  final Money maxReward;
  final List<Referral> referrals;

  int get signups => referrals.length;
}
