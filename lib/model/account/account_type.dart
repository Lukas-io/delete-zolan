enum AccountType {
  individual('INDIVIDUAL'),
  business('BUSINESS');

  const AccountType(this.wire);

  final String wire;

  static AccountType fromWire(String? value) {
    return values.firstWhere((type) => type.wire == value, orElse: () => AccountType.individual);
  }
}
