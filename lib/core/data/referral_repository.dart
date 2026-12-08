import 'package:zolan/core/data/mock_currencies.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_rates.dart';
import 'package:zolan/core/data/mock_referrals.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/referral/referral.dart';

abstract interface class ReferralRepository {
  Future<ReferralSummary> summary();
}

class MockReferralRepository implements ReferralRepository {
  MockReferralRepository(this._store);

  final MockAccountStore _store;

  @override
  Future<ReferralSummary> summary() async {
    // TODO(api): GAPS S12 and S40, no referral endpoint, the code, link, reward cap, history and earnings are mocked
    await MockLatency.wait();
    final code = '${_store.user.firstName.toUpperCase()}${MockReferrals.codeSuffix}';
    final referrals = _seedReferrals();
    return ReferralSummary(
      code: code,
      link: '${MockReferrals.linkBase}$code',
      earnings: Money(referrals.fold(0.0, (total, item) => total + MockRates.usdOf(item.reward)), MockCurrencies.usd),
      maxReward: Money(MockReferrals.maxRewardUsd, MockCurrencies.usd),
      referrals: referrals,
    );
  }

  List<Referral> _seedReferrals() {
    final now = DateTime.now();
    return [
      for (var i = 0; i < MockReferrals.names.length; i++)
        Referral(
          id: 'ref_${i + 1}',
          name: MockReferrals.names[i],
          joinedAt: now.subtract(Duration(days: 9 * (i + 1))),
          reward: Money(MockReferrals.rewardNgn, MockCurrencies.ngn),
        ),
    ];
  }
}
