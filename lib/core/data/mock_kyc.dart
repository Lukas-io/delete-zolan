import 'package:zolan/core/data/mock_account_store.dart';
import 'package:zolan/core/data/mock_messages.dart';
import 'package:zolan/core/data/mock_kyc_forms.dart';
import 'package:zolan/core/data/mock_latency.dart';
import 'package:zolan/core/data/mock_ledger.dart';
import 'package:zolan/core/data/mock_switches.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/kyc/kyc_form.dart';
import 'package:zolan/model/kyc/kyc_level.dart';
import 'package:zolan/model/transaction/app_notification.dart';
import 'package:zolan/model/account/kyc_flags.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/core/data/mock_kyc_text.dart';

// TODO(api): GAPS S18 and S19 levels 2 and 3 and the review result have no endpoints, level 1 follows GAPS F7
class MockKyc {
  MockKyc(this._store, this._ledger);

  static const Duration reviewDelay = Duration(seconds: 8);
  static const int ninLength = 11;

  final MockAccountStore _store;
  final MockLedger _ledger;

  // TODO(api): GAPS S74 the capability flags (move money, complete, verify card) are not served with the KYC state
  static KycFlags flagsFor(KycTier tier, AccountType accountType) {
    final canMoveMoney = tier != KycTier.none;
    final isComplete = tier == KycTier.tier3;
    return KycFlags(
      canMoveMoney: canMoveMoney,
      isComplete: isComplete,
      showsVerifyCard: accountType == AccountType.business ? !canMoveMoney : !isComplete,
    );
  }

  KycState state() {
    final levels = <KycLevel>[];
    var isPreviousApproved = true;
    for (final kind in KycLevelKind.values) {
      final stored = _store.kycLevels[kind]!;
      final isLocked = !isPreviousApproved && stored.status == KycLevelStatus.notStarted;
      levels.add(isLocked ? KycLevel(kind: kind, status: KycLevelStatus.locked) : stored);
      isPreviousApproved = stored.status == KycLevelStatus.approved;
    }
    return KycState(
      tier: _store.user.kycTier,
      status: _store.user.kycStatus,
      flags: _store.user.kycFlags,
      levels: levels,
    );
  }

  KycFormSpec form(KycLevelKind kind) => MockKycForms.of(kind);

  Future<KycState> submit(KycLevelKind kind, KycAnswers answers) async {
    await MockLatency.wait(MockCall.action);
    if (MockSwitches.kycSubmitFails.value) {
      throw const ZlApiException(MockMessages.kycSubmitFailed, statusCode: 500);
    }
    final level = state().levels.firstWhere((candidate) => candidate.kind == kind);
    if (!level.canStart) {
      throw const ZlApiException(MockMessages.kycLevelUnavailable, code: ZlErrorCode.validation, statusCode: 409);
    }
    _validate(kind, answers);
    _store.kycLevels[kind] = KycLevel(kind: kind, status: KycLevelStatus.inReview);
    _syncUser();
    Future<void>.delayed(reviewDelay, () => _decide(kind));
    return state();
  }

  KycState? reopenAddressReview() {
    if (_store.kycLevels[KycLevelKind.address]!.status != KycLevelStatus.approved) return null;
    _store.kycLevels[KycLevelKind.address] = const KycLevel(
      kind: KycLevelKind.address,
      status: KycLevelStatus.inReview,
    );
    _syncUser();
    Future<void>.delayed(reviewDelay, () => _decide(KycLevelKind.address));
    return state();
  }

  void _validate(KycLevelKind kind, KycAnswers answers) {
    for (final page in form(kind).pages.where((page) => answers.isMet(page.shownWhen))) {
      for (final field in page.fields.where((field) => answers.isMet(field.shownWhen))) {
        if (!field.isAnswered(answers)) {
          throw const ZlApiException(MockMessages.kycIncomplete, code: ZlErrorCode.validation, statusCode: 400);
        }
      }
    }
    final isNin = answers.textOf(MockKycForms.documentTypeId) == MockKycText.kycDocumentNin;
    final number = answers.textOf(MockKycForms.documentNumberId) ?? '';
    if (isNin && !RegExp('^\\d{$ninLength}\$').hasMatch(number)) {
      throw const ZlApiException(MockMessages.kycNinInvalid, code: ZlErrorCode.validation, statusCode: 400);
    }
  }

  void _decide(KycLevelKind kind) {
    if (_store.kycLevels[kind]!.status != KycLevelStatus.inReview) return;
    final isRejected = MockSwitches.kycReview.value == MockKycReview.reject;
    _store.kycLevels[kind] = KycLevel(
      kind: kind,
      status: isRejected ? KycLevelStatus.rejected : KycLevelStatus.approved,
      rejectionReason: isRejected ? MockMessages.kycRejectionReason : null,
    );
    _syncUser();
    if (!isRejected) {
      _ledger.addNotification(title: MockKycText.kycLevelApprovedNotification, kind: NotificationKind.verified);
    }
  }

  void _syncUser() {
    final levels = KycLevelKind.values.map((kind) => _store.kycLevels[kind]!).toList();
    final approvedCount = levels.takeWhile((level) => level.status == KycLevelStatus.approved).length;
    final tier = KycTier.values[approvedCount];
    final status = levels.any((level) => level.status == KycLevelStatus.inReview)
        ? KycStatus.processing
        : levels.any((level) => level.status == KycLevelStatus.rejected)
        ? KycStatus.failed
        : flagsFor(tier, _store.user.accountType).canMoveMoney
        ? KycStatus.verified
        : KycStatus.notSubmitted;
    _store.user = _store.user.copyWith(
      kycTier: tier,
      kycStatus: status,
      kycFlags: flagsFor(tier, _store.user.accountType),
    );
  }
}
