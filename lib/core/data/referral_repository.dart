import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_rates.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/referral/referral.dart';

abstract interface class ReferralRepository {
  Future<ReferralSummary> summary();
}

class MockReferralRepository implements ReferralRepository {
  MockReferralRepository(this._store);

  static const double _maxRewardUsd = 2;
  static const double _rewardNgn = 1003.12;
  static const List<String> _referralNames = ['Ayodeji Lawal', 'Fola Rush', 'James Sandra', 'Ash Yuri'];

  final MockAccountStore _store;

  @override
  Future<ReferralSummary> summary() async {
    // TODO(api): GAPS S12 and S40, no referral endpoint, the code, link, reward cap, history and earnings are mocked
    await MockLatency.wait();
    final code = '${_store.user.firstName.toUpperCase()}25';
    final referrals = _seedReferrals();
    return ReferralSummary(
      code: code,
      link: 'https://usezolan.com/invite/$code',
      earnings: Money(referrals.fold(0.0, (total, item) => total + MockRates.usdOf(item.reward)), Currency.usd),
      maxReward: Money(_maxRewardUsd, Currency.usd),
      referrals: referrals,
    );
  }

  List<Referral> _seedReferrals() {
    final now = DateTime.now();
    return [
      for (var i = 0; i < _referralNames.length; i++)
        Referral(
          id: 'ref_${i + 1}',
          name: _referralNames[i],
          joinedAt: now.subtract(Duration(days: 9 * (i + 1))),
          reward: Money(_rewardNgn, Currency.ngn),
        ),
    ];
  }
}
