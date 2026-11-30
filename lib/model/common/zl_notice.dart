enum ZlNoticeKind {
  failure,
  somethingWentWrong,
  passwordChanged,
  pinChanged,
  biometricEnableFailed,
  cardComingSoon,
  paymentReceived,
  addMoneyFailed,
  quoteFailed,
  conversionFailed,
  stepUpMethodUnavailable,
  deviceRevoked,
  otherDevicesRevoked,
}

class ZlNotice {
  const ZlNotice(this.kind, {this.detail});

  final ZlNoticeKind kind;
  final String? detail;
}
