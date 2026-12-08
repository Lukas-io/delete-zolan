import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/payment_channel.dart';
import 'package:zolan/model/payment/payout_currency.dart';

class Beneficiary {
  const Beneficiary({
    required this.id,
    required this.name,
    required this.channel,
    required this.currency,
    required this.payout,
    required this.createdAt,
    this.bankName,
    this.accountNumber,
    this.alipayId,
    this.wechatId,
    this.walletAddress,
    this.network,
  });

  factory Beneficiary.fromJson(Map<String, dynamic> json) {
    return Beneficiary(
      id: json['id'] as String,
      name: json['name'] as String,
      channel: PaymentChannel.fromCode(json['channel'] as String?),
      bankName: json['bankName'] as String?,
      accountNumber: json['accountNumber'] as String?,
      alipayId: json['alipayId'] as String?,
      wechatId: json['wechatId'] as String?,
      walletAddress: json['walletAddress'] as String?,
      network: json['network'] as String?,
      currency: Currency.fromCode(json['currency'] as String),
      payout: PayoutCurrency.fromJson(json['payout'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String name;
  final PaymentChannel channel;
  final String? bankName;
  final String? accountNumber;
  final String? alipayId;
  final String? wechatId;
  final String? walletAddress;
  final String? network;
  final Currency currency;
  final PayoutCurrency payout;
  final DateTime createdAt;

  String get country => payout.country;

  String get initials => ZlFormat.initials(name);

  String get identifier {
    switch (channel) {
      case PaymentChannel.bank:
        return accountNumber ?? '';
      case PaymentChannel.alipay:
        return alipayId ?? '';
      case PaymentChannel.wechat:
        return wechatId ?? '';
      case PaymentChannel.crypto:
        return walletAddress ?? '';
    }
  }

  String get displayDetail {
    switch (channel) {
      case PaymentChannel.bank:
        final masked = ZlFormat.maskedAccount(accountNumber ?? '');
        final bank = bankName;
        return bank == null || bank.isEmpty ? masked : '$bank · $masked';
      case PaymentChannel.alipay:
        return 'Alipay · ${alipayId ?? ''}';
      case PaymentChannel.wechat:
        return 'WeChat · ${wechatId ?? ''}';
      case PaymentChannel.crypto:
        final short = ZlFormat.shortAddress(walletAddress ?? '');
        final net = network;
        return net == null || net.isEmpty ? short : '$net · $short';
    }
  }

  Beneficiary copyWith({
    String? id,
    String? name,
    PaymentChannel? channel,
    String? bankName,
    String? accountNumber,
    String? alipayId,
    String? wechatId,
    String? walletAddress,
    String? network,
    Currency? currency,
    PayoutCurrency? payout,
    DateTime? createdAt,
  }) {
    return Beneficiary(
      id: id ?? this.id,
      name: name ?? this.name,
      channel: channel ?? this.channel,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      alipayId: alipayId ?? this.alipayId,
      wechatId: wechatId ?? this.wechatId,
      walletAddress: walletAddress ?? this.walletAddress,
      network: network ?? this.network,
      currency: currency ?? this.currency,
      payout: payout ?? this.payout,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'channel': channel.code,
    'bankName': bankName,
    'accountNumber': accountNumber,
    'alipayId': alipayId,
    'wechatId': wechatId,
    'walletAddress': walletAddress,
    'network': network,
    'currency': currency.code,
    'payout': payout.toJson(),
    'createdAt': createdAt.toIso8601String(),
  };
}
