import 'package:zolan/model/business/business_document.dart';

class BusinessAddress {
  const BusinessAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.proofType,
    this.proof,
  });

  final String street;
  final String city;
  final String state;
  final String country;
  final String postalCode;
  final String proofType;
  final BusinessDocument? proof;

  String get line => [street, city, state, country, postalCode].where((part) => part.isNotEmpty).join(', ');

  BusinessAddress copyWith({
    String? street,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    String? proofType,
    BusinessDocument? proof,
    bool clearProof = false,
  }) {
    return BusinessAddress(
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      proofType: proofType ?? this.proofType,
      proof: clearProof ? null : proof ?? this.proof,
    );
  }
}
