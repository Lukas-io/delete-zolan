import 'package:zolan/model/kyc/kyc_upload.dart';

class AddressFields {
  const AddressFields({
    required this.houseNumber,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    this.bill,
  });

  factory AddressFields.fromStreetLine({
    required String streetLine,
    required String city,
    required String state,
    required String postalCode,
    KycUpload? bill,
  }) {
    final match = RegExp(r'^(\S+)\s+(.+)$').firstMatch(streetLine.trim());
    return AddressFields(
      houseNumber: match?.group(1) ?? '',
      street: match?.group(2) ?? streetLine,
      city: city,
      state: state,
      postalCode: postalCode,
      bill: bill,
    );
  }

  final String houseNumber;
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final KycUpload? bill;

  String get streetLine => '$houseNumber $street'.trim();
}
