class UserAddress {
  const UserAddress({
    required this.houseNumber,
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
  });

  final String houseNumber;
  final String street;
  final String city;
  final String state;
  final String postalCode;

  String get line =>
      ['$houseNumber $street'.trim(), city, state, postalCode].where((part) => part.isNotEmpty).join(', ');
}
