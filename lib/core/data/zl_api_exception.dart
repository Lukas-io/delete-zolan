enum ZlErrorCode {
  unknown,
  validation,
  offline,
  timeout,
  outcomeUnknown,
  insecureConnection,
  sessionExpired,
  sessionRevoked,
  accountSuspended,
  pinIncorrect,
  pinLocked,
  stepUpRequired,
  rateLimited,
  limitExceeded,
  beneficiaryCoolingOff,
  newDeviceCoolingOff,
  deviceUnverified,
  deviceRestricted,
  guardRefused,
  kycRequired,
  channelDisabled,
  upgradeRequired,
  maintenance,
  quoteExpired,
  idempotencyConflict,
  payeeUnresolved,
  accountHasBalance,
  accountHasPending;

  String get wire => name.replaceAllMapped(RegExp('[A-Z]'), (match) => '_${match[0]!.toLowerCase()}');

  bool get endsSession =>
      this == sessionExpired || this == sessionRevoked || this == accountSuspended || this == pinLocked;

  static ZlErrorCode fromWire(String? value) {
    for (final code in values) {
      if (code.wire == value) return code;
    }
    return unknown;
  }
}

class ZlApiException implements Exception {
  const ZlApiException(this.message, {this.code = ZlErrorCode.unknown, this.details = const {}});

  final String message;
  final ZlErrorCode code;
  final Map<String, Object?> details;

  @override
  String toString() => message;
}
