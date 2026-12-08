abstract final class AuthForgotCopy {
  static const String emailTitle = 'Forgot Password';
  static const String emailSubtitle = "We'll send a 6-digit verification code to this email";
  static const String emailLabel = 'Email Address';
  static const String emailPlaceholder = 'Email Address';
  static const String emailInvalid = 'This email is invalid';
  static const String requestOtp = 'Request OTP';

  static const String otpTitle = 'Verify your email';
  static const String resendPrompt = "Didn't receive a code?";
  static const String resendAction = 'Resend';
  static const String otpIncorrect = 'That code is incorrect. Try again.';
  static const String resendSent = 'A new code is on its way.';

  static const String newPasswordTitle = 'Enter new password';
  static const String newPasswordSubtitle = 'Minimum of 8 characters';
  static const String newPasswordLabel = 'New password';
  static const String newPasswordPlaceholder = 'New password';
  static const String confirmPasswordLabel = 'Confirm Password';
  static const String confirmPasswordPlaceholder = 'Confirm Password';
  static const String passwordTooShort = 'Password does not meet the requirements.';
  static const String passwordMismatch = 'Passwords do not match';

  // TODO(design): N12 the design shows the PIN success body here, the body below is written for the password reset
  static const String successTitle = 'New password created successfully';
  static const String successBody = 'You can now log in with your new password.';

  static String otpSubtitle(String email) => 'Enter the 6-digit code that was sent to your $email';

  static String resendCountdown(int seconds) => 'Resend code in ${seconds}s';
}
