import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/account/user_profile.dart';
import 'package:zolan/model/common/currency.dart';
import 'package:zolan/model/common/money.dart';
import 'package:zolan/model/wallet/quote.dart';
import 'package:zolan/model/account/kyc_flags.dart';

abstract final class ZlWire {
  static const int apiDecimals = 8;

  static Money money(String text, Currency currency) {
    final match = RegExp(r'^(-)?(\d+)(?:\.(\d*))?$').firstMatch(text.trim());
    if (match == null) throw FormatException('Not a decimal amount', text);
    final whole = match.group(2)!;
    final fraction = (match.group(3) ?? '').padRight(apiDecimals, '0');
    final kept = fraction.substring(0, currency.decimals);
    final roundsUp = fraction.codeUnitAt(currency.decimals) >= 0x35;
    final minor = int.parse('$whole$kept') + (roundsUp ? 1 : 0);
    return Money.fromMinor(match.group(1) == null ? minor : -minor, currency);
  }

  static String amount(Money value) {
    final text = value.abs().decimalString;
    final separator = text.indexOf('.');
    final whole = separator < 0 ? text : text.substring(0, separator);
    final fraction = separator < 0 ? '' : text.substring(separator + 1);
    final sign = value.isNegative ? '-' : '';
    return '$sign$whole.${fraction.padRight(apiDecimals, '0')}';
  }

  static UserProfile user(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      username: json['username'] as String? ?? '',
      emailAlias: json['emailAlias'] as String? ?? '',
      phoneNumber: json['phoneNumber'] as String? ?? '',
      country: json['country'] as String? ?? '',
      hasOnboarded: json['hasOnboarded'] as bool? ?? false,
      emailTwoFactorEnabled: json['emailTwoFactorEnabled'] as bool? ?? true,
      kycTier: KycTier.fromWire(json['kycTier'] as String?),
      kycStatus: KycStatus.fromWire(json['kycStatus'] as String?),
      kycFlags: KycFlags.fromJson(json['kycFlags'] as Map<String, dynamic>? ?? const {}),
      createdAt: DateTime.parse(json['createdAt'] as String),
      accountType: AccountType.fromWire(json['accountType'] as String?),
    );
  }

  static ConversionQuote quote(Map<String, dynamic> json) {
    final from = Currency.fromCode(json['from'] as String);
    final to = Currency.fromCode(json['to'] as String);
    return ConversionQuote(
      quoteId: json['quoteId'] as String,
      from: from,
      to: to,
      fromAmount: money(json['fromAmount'] as String, from),
      feeAmount: money(json['feeAmount'] as String, from),
      totalAmount: money(json['totalAmount'] as String, from),
      netFromAmount: money(json['netFromAmount'] as String, from),
      toAmount: money(json['toAmount'] as String, to),
      rate: double.parse(json['rate'].toString()),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      isSufficient: json['isSufficient'] as bool,
    );
  }
}
