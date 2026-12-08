import 'dart:math' as math;

import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payout_currency.dart';

enum ServerNoticeKind {
  firstPayment,
  beneficiaryCoolingOff,
  newDeviceCoolingOff,
  limitExceeded,
  unusualActivity,
  other,
}

class ServerNotice {
  const ServerNotice({required this.kind, required this.message, this.isBlocking = false, this.details = const {}});

  final ServerNoticeKind kind;
  final String message;
  final bool isBlocking;
  final Map<String, Object?> details;
}

class PaymentPreview {
  const PaymentPreview({
    required this.id,
    required this.channel,
    required this.amount,
    required this.fee,
    required this.total,
    required this.payout,
    required this.receiveMinor,
    required this.rate,
    required this.payeeName,
    required this.isPayeeMatch,
    required this.expiresAt,
    required this.isSufficient,
    required this.proofMethods,
    this.notices = const [],
  });

  final String id;
  final PaymentChannel channel;
  final Money amount;
  final Money fee;
  final Money total;
  final PayoutCurrency payout;
  final int receiveMinor;
  final double rate;
  final String payeeName;
  final bool isPayeeMatch;
  final DateTime expiresAt;
  final List<ServerNotice> notices;
  final Set<String> proofMethods;
  final bool isSufficient;

  double get receive => receiveMinor / math.pow(10, payout.decimals);

  bool get isExpired => !DateTime.now().isBefore(expiresAt);

  bool get hasBlockingNotice => notices.any((notice) => notice.isBlocking);

  bool get isBlocked => hasBlockingNotice || !isPayeeMatch;

  bool sameTerms(PaymentPreview other) {
    return other.amount == amount &&
        other.fee == fee &&
        other.total == total &&
        other.receiveMinor == receiveMinor &&
        other.payeeName == payeeName &&
        other.channel == channel;
  }
}
