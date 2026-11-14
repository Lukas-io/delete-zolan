enum SignupStep {
  nationality(0.05),
  email(0.11),
  otp(0.28),
  details(0.41),
  password(0.41),
  pin(0.68),
  pinConfirm(0.91);

  const SignupStep(this.progress);

  final double progress;

  bool get usesKeyboard => switch (this) {
    email || otp || details || password => true,
    nationality || pin || pinConfirm => false,
  };

  bool get usesPinPad => this == pin || this == pinConfirm;

  bool get hasContinue => switch (this) {
    nationality || email || details || password => true,
    otp || pin || pinConfirm => false,
  };

  SignupStep? get next => index + 1 < values.length ? values[index + 1] : null;

  SignupStep? get previous => switch (this) {
    nationality => null,
    details => email,
    _ => values[index - 1],
  };
}
