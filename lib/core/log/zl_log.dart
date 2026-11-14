import 'package:flutter/foundation.dart';

abstract final class ZlRedactor {
  static const String mask = '***';

  static const Set<String> _exactKeys = {'code', 'card', 'number', 'document'};

  static const List<String> _keyFragments = [
    'phone',
    'cardnumber',
    'accountnumber',
    'idnumber',
    'verificationcode',
    'otp',
    'pin',
    'passcode',
    'privatekey',
    'mnemonic',
    'password',
    'token',
    'secret',
    'cookie',
    'authorization',
    'bvn',
    'nin',
    'dob',
    'dateofbirth',
    'firstname',
    'lastname',
    'fullname',
    'name',
    'email',
    'address',
    'iban',
    'cvv',
    'selfie',
    'signature',
    'nonce',
    'challengeid',
    'publickey',
    'alipayid',
    'wechatid',
  ];

  static final RegExp _keySeparators = RegExp(r'[_\-\s.]');
  static final RegExp _email = RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+');
  static final RegExp _jwt = RegExp(r'eyJ[\w-]+\.[\w-]+\.[\w-]+');
  static final RegExp _bearer = RegExp(r'Bearer\s+\S+', caseSensitive: false);
  static final RegExp _evmAddress = RegExp(r'0x[a-fA-F0-9]{16,}');
  static final RegExp _tronAddress = RegExp(r'\bT[1-9A-HJ-NP-Za-km-z]{33}\b');
  static final RegExp _isoDate = RegExp(r'\b\d{4}[-/.]\d{1,2}[-/.]\d{1,2}\b');
  static final RegExp _dayFirstDate = RegExp(r'\b\d{1,2}[-/.]\d{1,2}[-/.]\d{2,4}\b');
  static final RegExp _digitRun = RegExp(r'\+?\d(?:[\s\-.()]*\d){5,}');

  static bool isSensitiveKey(String key) {
    final normalized = key.toLowerCase().replaceAll(_keySeparators, '');
    return _exactKeys.contains(normalized) || _keyFragments.any(normalized.contains);
  }

  static String redactText(String text) => text
      .replaceAll(_bearer, mask)
      .replaceAll(_jwt, mask)
      .replaceAll(_email, mask)
      .replaceAll(_evmAddress, mask)
      .replaceAll(_tronAddress, mask)
      .replaceAll(_isoDate, mask)
      .replaceAll(_dayFirstDate, mask)
      .replaceAll(_digitRun, mask);

  static Object? redact(Object? value) => switch (value) {
    null => null,
    final bool flag => flag,
    final num number => redactText('$number') == '$number' ? number : mask,
    final Map<dynamic, dynamic> map => {
      for (final entry in map.entries)
        entry.key: isSensitiveKey('${entry.key}') ? mask : redact(entry.value),
    },
    final Iterable<dynamic> items => [for (final item in items) redact(item)],
    final String text => redactText(text),
    _ => redactText('$value'),
  };
}

enum ZlLogLevel { debug, warn, error }

class ZlLogRecord {
  const ZlLogRecord({required this.level, required this.message, this.data = const {}, this.stack});

  final ZlLogLevel level;
  final String message;
  final Object? data;
  final String? stack;
}

abstract final class ZlLog {
  static const String _tag = 'zolan';

  static void Function(ZlLogRecord record)? reporter;

  static void debug(String event, [Map<String, Object?> data = const {}]) {
    if (!kDebugMode) return;
    _emit(ZlLogLevel.debug, event, data);
  }

  static void warn(String event, [Map<String, Object?> data = const {}]) => _emit(ZlLogLevel.warn, event, data);

  static void error(Object error, StackTrace stack) {
    final record = ZlLogRecord(
      level: ZlLogLevel.error,
      message: '${error.runtimeType}: ${ZlRedactor.redactText('$error')}',
      stack: ZlRedactor.redactText('$stack'),
    );
    _deliver(record);
  }

  static void _emit(ZlLogLevel level, String event, Map<String, Object?> data) {
    _deliver(ZlLogRecord(level: level, message: ZlRedactor.redactText(event), data: ZlRedactor.redact(data)));
  }

  static void _deliver(ZlLogRecord record) {
    reporter?.call(record);
    if (kReleaseMode) return;
    final data = record.data;
    final suffix = data == null || (data is Map && data.isEmpty) ? '' : ' $data';
    debugPrint('[$_tag] ${record.level.name[0].toUpperCase()} ${record.message}$suffix');
    if (kDebugMode && record.stack != null) debugPrint(record.stack);
  }
}
