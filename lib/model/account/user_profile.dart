import 'package:zolan/core/format/money_format.dart';
import 'package:zolan/model/account/kyc_status.dart';

class UserProfile {
  const UserProfile({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.countryDialCode,
    required this.country,
    required this.kycStatus,
    required this.createdAt,
    this.avatarUrl,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      firstName: json['firstName'] as String,
      lastName: json['lastName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String,
      countryDialCode: json['countryDialCode'] as String,
      country: json['country'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      kycStatus: KycStatus.fromCode(json['kycStatus'] as String?),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String countryDialCode;
  final String country;
  final String? avatarUrl;
  final KycStatus kycStatus;
  final DateTime createdAt;

  String get fullName => '$firstName $lastName'.trim();

  String get initials => ZlFormat.initials(fullName);

  String get formattedPhone => ZlFormat.phone(countryDialCode, phone);

  bool get isVerified => kycStatus.isVerified;

  UserProfile copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? email,
    String? phone,
    String? countryDialCode,
    String? country,
    String? avatarUrl,
    KycStatus? kycStatus,
    DateTime? createdAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      countryDialCode: countryDialCode ?? this.countryDialCode,
      country: country ?? this.country,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      kycStatus: kycStatus ?? this.kycStatus,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phone': phone,
    'countryDialCode': countryDialCode,
    'country': country,
    'avatarUrl': avatarUrl,
    'kycStatus': kycStatus.name,
    'createdAt': createdAt.toIso8601String(),
  };
}
