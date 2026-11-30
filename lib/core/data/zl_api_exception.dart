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
  channelDisabled,
  upgradeRequired,
  maintenance,
  quoteExpired,
  idempotencyConflict,
  payeeUnresolved,
  accountHasBalance,
  accountHasPending,
  kycTierRequired('KYC_TIER_REQUIRED'),
  emailAlreadyExists('EMAIL_ALREADY_EXISTS');

  const ZlErrorCode([this._serverWire]);

  final String? _serverWire;

  bool get isServerCode => _serverWire != null;

  String get wire => _serverWire ?? name.replaceAllMapped(RegExp('[A-Z]'), (match) => '_${match[0]!.toLowerCase()}');

  bool get endsSession =>
      this == sessionExpired || this == sessionRevoked || this == accountSuspended || this == pinLocked;

  static ZlErrorCode fromWire(String? value) {
    for (final code in values) {
      if (code.wire == value) return code;
    }
    return unknown;
  }
}

class ZlFieldError {
  const ZlFieldError({required this.field, required this.message});

  factory ZlFieldError.fromJson(Map<String, dynamic> json) {
    return ZlFieldError(field: json['field'] as String? ?? '', message: json['message'] as String? ?? '');
  }

  final String field;
  final String message;
}

class ZlApiException implements Exception {
  const ZlApiException(
    this.message, {
    this.code = ZlErrorCode.unknown,
    this.details = const {},
    this.statusCode,
    this.fieldErrors = const [],
  });

  // TODO(api): GAPS E10, only KYC_TIER_REQUIRED and EMAIL_ALREADY_EXISTS carry a code, the rest are client codes
  factory ZlApiException.fromEnvelope(Map<String, dynamic> envelope, {int? statusCode}) {
    final errors = envelope['errors'];
    return ZlApiException(
      envelope['message'] as String? ?? '',
      code: ZlErrorCode.fromWire(envelope['code'] as String?),
      statusCode: statusCode,
      fieldErrors: [
        if (errors is List)
          for (final item in errors)
            if (item is Map<String, dynamic>) ZlFieldError.fromJson(item),
      ],
    );
  }

  final String message;
  final ZlErrorCode code;
  final Map<String, Object?> details;
  final int? statusCode;
  final List<ZlFieldError> fieldErrors;

  String? messageFor(String field) {
    for (final error in fieldErrors) {
      if (error.field == field) return error.message;
    }
    return null;
  }

  @override
  String toString() => message;
}
