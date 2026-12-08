import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/kyc_status.dart';
import 'package:zolan/model/account/kyc_tier.dart';
import 'package:zolan/model/account/next_of_kin.dart';
import 'package:zolan/model/account/user_address.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.emailAlias,
    required this.phoneNumber,
    required this.country,
    required this.hasOnboarded,
    required this.emailTwoFactorEnabled,
    required this.kycTier,
    required this.kycStatus,
    required this.createdAt,
    // TODO(api): no account type field on the server (GAPS B5, draft 27)
    this.accountType = AccountType.individual,
    this.address,
    this.nextOfKin,
    this.photoPath,
    this.isAuthenticatorEnabled = false,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String username;
  final String emailAlias;
  final String phoneNumber;
  final String country;
  final bool hasOnboarded;
  final bool emailTwoFactorEnabled;
  final KycTier kycTier;
  final KycStatus kycStatus;
  final DateTime createdAt;
  final AccountType accountType;
  final UserAddress? address;
  final NextOfKin? nextOfKin;
  final String? photoPath;
  final bool isAuthenticatorEnabled;

  static const Map<String, String> _countryNames = {
    'NG': 'Nigeria',
    'GH': 'Ghana',
    'KE': 'Kenya',
    'ZA': 'South Africa',
    'US': 'United States',
    'GB': 'United Kingdom',
  };

  String get countryName => _countryNames[country] ?? country;

  String get fullName => '$firstName $lastName'.trim();

  String get initials => ZlFormat.initials(fullName);

  bool get canMoveMoney => kycTier.canMoveMoney;

  bool get isBusiness => accountType == AccountType.business;

  KycState get kyc => KycState(tier: kycTier, status: kycStatus);

  UserProfile copyWith({
    String? email,
    String? firstName,
    String? lastName,
    String? username,
    String? phoneNumber,
    String? country,
    bool? hasOnboarded,
    bool? emailTwoFactorEnabled,
    KycTier? kycTier,
    KycStatus? kycStatus,
    AccountType? accountType,
    UserAddress? address,
    NextOfKin? nextOfKin,
    String? photoPath,
    bool? isAuthenticatorEnabled,
  }) {
    return UserProfile(
      id: id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      username: username ?? this.username,
      emailAlias: emailAlias,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      country: country ?? this.country,
      hasOnboarded: hasOnboarded ?? this.hasOnboarded,
      emailTwoFactorEnabled: emailTwoFactorEnabled ?? this.emailTwoFactorEnabled,
      kycTier: kycTier ?? this.kycTier,
      kycStatus: kycStatus ?? this.kycStatus,
      createdAt: createdAt,
      accountType: accountType ?? this.accountType,
      address: address ?? this.address,
      nextOfKin: nextOfKin ?? this.nextOfKin,
      photoPath: photoPath ?? this.photoPath,
      isAuthenticatorEnabled: isAuthenticatorEnabled ?? this.isAuthenticatorEnabled,
    );
  }
}
