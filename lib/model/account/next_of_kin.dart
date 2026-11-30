class NextOfKin {
  const NextOfKin({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.relationship,
    required this.phone,
    required this.address,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String relationship;
  final String phone;
  final String address;

  String get fullName => '$firstName $lastName'.trim();
}
