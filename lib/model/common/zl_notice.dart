enum ZlNoticeKind {
  failure,
  somethingWentWrong,
  passwordChanged,
  pinChanged,
  biometricEnableFailed,
  quoteFailed,
  conversionFailed,
  stepUpMethodUnavailable,
  deviceRevoked,
  otherDevicesRevoked,
  addressReverification,
}

class ZlNotice {
  const ZlNotice(this.kind, {this.detail});

  final ZlNoticeKind kind;
  final String? detail;
}
