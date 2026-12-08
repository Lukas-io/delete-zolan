import 'package:flutter/material.dart';
import 'package:zolan/core/copy/kyc_copy.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/widgets/zl_badge.dart';
import 'package:zolan/model/kyc/kyc_level.dart';

extension KycLevelKindView on KycLevelKind {
  String get title => switch (this) {
    KycLevelKind.identity => KycCopy.identityTitle,
    KycLevelKind.address => KycCopy.addressTitle,
    KycLevelKind.dueDiligence => KycCopy.dueDiligenceTitle,
  };

  String get body => switch (this) {
    KycLevelKind.identity => KycCopy.identityBody,
    KycLevelKind.address => KycCopy.addressBody,
    KycLevelKind.dueDiligence => KycCopy.dueDiligenceBody,
  };

  ZlIcons get icon => switch (this) {
    KycLevelKind.identity => ZlIcons.idCard,
    KycLevelKind.address => ZlIcons.location,
    KycLevelKind.dueDiligence => ZlIcons.document,
  };
}

extension KycLevelView on KycLevel {
  // TODO(design): N80 the Account verification cards draw Verified and Under review only
  Widget get badge => switch (status) {
    KycLevelStatus.approved => const ZlBadge.success(label: KycCopy.statusApproved),
    KycLevelStatus.inReview => const ZlBadge.pending(label: KycCopy.statusInReview),
    KycLevelStatus.rejected => const ZlBadge.failed(label: KycCopy.statusRejected),
    KycLevelStatus.locked => const ZlBadge(label: KycCopy.statusLocked, tone: ZlBadgeTone.neutral),
    KycLevelStatus.notStarted => const ZlBadge(label: KycCopy.statusNotVerified, tone: ZlBadgeTone.neutral),
  };

  String get subtitle => switch (status) {
    KycLevelStatus.rejected => rejectionReason ?? KycCopy.rejectedBody,
    KycLevelStatus.locked => KycCopy.lockedBody,
    _ => kind.body,
  };
}
