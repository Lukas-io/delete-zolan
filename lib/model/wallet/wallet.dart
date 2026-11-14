import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';

class AccountDetails {
  const AccountDetails({
    required this.accountName,
    this.bankName,
    this.accountNumber,
    this.swiftCode,
    this.routingNumber,
    this.reference,
    this.walletAddress,
    this.network,
  });

  factory AccountDetails.fromJson(Map<String, dynamic> json) {
    return AccountDetails(
      accountName: json['accountName'] as String,
      bankName: json['bankName'] as String?,
      accountNumber: json['accountNumber'] as String?,
      swiftCode: json['swiftCode'] as String?,
      routingNumber: json['routingNumber'] as String?,
      reference: json['reference'] as String?,
      walletAddress: json['walletAddress'] as String?,
      network: json['network'] as String?,
    );
  }

  final String accountName;
  final String? bankName;
  final String? accountNumber;
  final String? swiftCode;
  final String? routingNumber;
  final String? reference;
  final String? walletAddress;
  final String? network;

  bool get isCrypto => walletAddress != null;

  AccountDetails copyWith({
    String? accountName,
    String? bankName,
    String? accountNumber,
    String? swiftCode,
    String? routingNumber,
    String? reference,
    String? walletAddress,
    String? network,
  }) {
    return AccountDetails(
      accountName: accountName ?? this.accountName,
      bankName: bankName ?? this.bankName,
      accountNumber: accountNumber ?? this.accountNumber,
      swiftCode: swiftCode ?? this.swiftCode,
      routingNumber: routingNumber ?? this.routingNumber,
      reference: reference ?? this.reference,
      walletAddress: walletAddress ?? this.walletAddress,
      network: network ?? this.network,
    );
  }

  Map<String, dynamic> toJson() => {
    'accountName': accountName,
    'bankName': bankName,
    'accountNumber': accountNumber,
    'swiftCode': swiftCode,
    'routingNumber': routingNumber,
    'reference': reference,
    'walletAddress': walletAddress,
    'network': network,
  };
}

class Wallet {
  const Wallet({
    required this.currency,
    required this.balance,
    this.accountDetails,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    final details = json['accountDetails'] as Map<String, dynamic>?;
    return Wallet(
      currency: Currency.fromCode(json['currency'] as String),
      balance: Money.fromJson(json['balance'] as Map<String, dynamic>),
      accountDetails: details == null ? null : AccountDetails.fromJson(details),
    );
  }

  final Currency currency;
  final Money balance;
  final AccountDetails? accountDetails;

  bool get hasAccount => accountDetails != null;

  double get usdValue => balance.amount * currency.usdPerUnit;

  static List<Wallet> ranked(Iterable<Wallet> wallets) {
    final order = Currency.values;
    return wallets.toList()..sort((a, b) {
      final byValue = b.usdValue.compareTo(a.usdValue);
      if (byValue != 0) return byValue;
      if (a.hasAccount != b.hasAccount) return a.hasAccount ? -1 : 1;
      return order.indexOf(a.currency).compareTo(order.indexOf(b.currency));
    });
  }

  Wallet copyWith({
    Currency? currency,
    Money? balance,
    AccountDetails? accountDetails,
  }) {
    return Wallet(
      currency: currency ?? this.currency,
      balance: balance ?? this.balance,
      accountDetails: accountDetails ?? this.accountDetails,
    );
  }

  Map<String, dynamic> toJson() => {
    'currency': currency.code,
    'balance': balance.toJson(),
    'accountDetails': accountDetails?.toJson(),
  };
}
