import 'package:flutter/material.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/model/kyc/kyc_level.dart';

extension KycLevelKindView on KycLevelKind {
  String title(BuildContext context) => switch (this) {
    KycLevelKind.identity => context.strings.kycIdentityTitle,
    KycLevelKind.address => context.strings.kycAddressTitle,
    KycLevelKind.dueDiligence => context.strings.kycDueDiligenceTitle,
  };

  String body(BuildContext context) => switch (this) {
    KycLevelKind.identity => context.strings.kycIdentityBody,
    KycLevelKind.address => context.strings.kycAddressBody,
    KycLevelKind.dueDiligence => context.strings.kycDueDiligenceBody,
  };

  ZlIcons get icon => switch (this) {
    KycLevelKind.identity => ZlIcons.idCard,
    KycLevelKind.address => ZlIcons.location,
    KycLevelKind.dueDiligence => ZlIcons.document,
  };
}

extension KycLevelView on KycLevel {
  // TODO(design): N80 the Account verification cards draw Verified and Under review only
  Widget badge(BuildContext context) => switch (status) {
    KycLevelStatus.approved => ZlBadge.success(label: context.strings.kycStatusApproved),
    KycLevelStatus.inReview => ZlBadge.pending(label: context.strings.kycStatusInReview),
    KycLevelStatus.rejected => ZlBadge.failed(label: context.strings.kycStatusRejected),
    KycLevelStatus.locked => ZlBadge(label: context.strings.kycStatusLocked, tone: ZlBadgeTone.neutral),
    KycLevelStatus.notStarted => ZlBadge(label: context.strings.kycStatusNotVerified, tone: ZlBadgeTone.neutral),
  };

  String subtitle(BuildContext context) => switch (status) {
    KycLevelStatus.rejected => rejectionReason ?? context.strings.kycRejectedBody,
    KycLevelStatus.locked => context.strings.kycLockedBody,
    _ => kind.body(context),
  };
}
