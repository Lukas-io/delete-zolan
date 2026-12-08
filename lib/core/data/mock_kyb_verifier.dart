import 'package:zolan/core/data/mock_messages.dart';
import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/business/kyb_state.dart';
import 'package:zolan/model/transaction/app_notification.dart';

class MockKybVerifier {
  MockKybVerifier(this._store, this._ledger);

  static const Duration reviewDelay = Duration(seconds: 10);

  final MockAccountStore _store;
  final MockLedger _ledger;

  void startReview() {
    _store.business.submittedStatus = KybStatus.inReview;
    _store.user = _store.user.copyWith(kycStatus: KycStatus.processing);
    Future<void>.delayed(reviewDelay, () {
      if (MockSwitches.kybAutoVerify.value) approveNow();
    });
  }

  void approveNow() {
    final business = _store.business;
    if (business.submittedStatus != KybStatus.inReview) return;
    business.submittedStatus = KybStatus.verified;
    _store.user = _store.user.copyWith(kycTier: KycTier.tier1, kycStatus: KycStatus.verified);
    _ledger.provisionNgnAccount(holder: business.profile.businessName, reference: 'ZLN-${_store.user.id}');
    _ledger.addNotification(title: MockMessages.businessVerified, kind: NotificationKind.verified);
    _ledger.notifyChanged();
  }
}
