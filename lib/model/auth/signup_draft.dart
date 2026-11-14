class SignupDraft {
  SignupDraft({
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.countryDialCode = '+234',
    this.country = 'Nigeria',
    this.password = '',
    this.referralCode = '',
    this.acceptedTerms = false,
  });

  factory SignupDraft.fromJson(Map<String, dynamic> json) {
    return SignupDraft(
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      countryDialCode: json['countryDialCode'] as String? ?? '+234',
      country: json['country'] as String? ?? 'Nigeria',
      password: json['password'] as String? ?? '',
      referralCode: json['referralCode'] as String? ?? '',
      acceptedTerms: json['acceptedTerms'] as bool? ?? false,
    );
  }

  String fullName;
  String email;
  String phone;
  String countryDialCode;
  String country;
  String password;
  String referralCode;
  bool acceptedTerms;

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
    return fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
  }

  SignupDraft copyWith({
    String? fullName,
    String? email,
    String? phone,
    String? countryDialCode,
    String? country,
    String? password,
    String? referralCode,
    bool? acceptedTerms,
  }) {
    return SignupDraft(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      countryDialCode: countryDialCode ?? this.countryDialCode,
      country: country ?? this.country,
      password: password ?? this.password,
      referralCode: referralCode ?? this.referralCode,
      acceptedTerms: acceptedTerms ?? this.acceptedTerms,
    );
  }

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'email': email,
    'phone': phone,
    'countryDialCode': countryDialCode,
    'country': country,
    'password': password,
    'referralCode': referralCode,
    'acceptedTerms': acceptedTerms,
  };
}
