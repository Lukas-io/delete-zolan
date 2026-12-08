class SignupDraft {
  const SignupDraft({
    required this.countryDialCode,
    required this.country,
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.password = '',
    this.referralCode = '',
    this.acceptedTerms = false,
  });

  final String fullName;
  final String email;
  final String phone;
  final String countryDialCode;
  final String country;
  final String password;
  final String referralCode;
  final bool acceptedTerms;

  String get firstName {
    final parts = _nameParts;
    return parts.isEmpty ? '' : parts.first;
  }

  String get lastName {
    final parts = _nameParts;
    return parts.length < 2 ? '' : parts.sublist(1).join(' ');
  }

  String get fullPhone => '$countryDialCode$phone';

  List<String> get _nameParts {
    return fullName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  }
}
