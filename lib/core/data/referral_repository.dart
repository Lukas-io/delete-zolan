import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/model/common/currency.dart';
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
    // TODO(api): S12 draft 33, no referral endpoint, the code, link, signups and earnings are mocked
    await MockLatency.wait();
    final code = '${_store.user.firstName.toUpperCase()}25';
    return ReferralSummary(
      code: code,
      link: 'https://usezolan.com/invite/$code',
      earnings: Money.zero(Currency.usd),
      referrals: const [],
    );
  }
}
