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
}
