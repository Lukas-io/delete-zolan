abstract final class AuthSignupCopy {
  // TODO(design): N12 the design pasted Business sign up copy on the Personal steps, this subtitle is neutral
  static const String supporting = 'Create your account to send, receive and hold money across borders.';
  static const String genericError = 'Something went wrong. Please try again.';

  static const String nationalityTitle = 'Nationality';
  static const String countryLabel = 'Country';
  static const String countryPlaceholder = 'Select country';
  static const String countrySheetTitle = 'Select Country';

  static const String emailTitle = 'Enter your email address';
  static const String emailLabel = 'Email Address';
  static const String emailPlaceholder = 'Email Address';
  static const String emailInvalid = 'Enter a valid email address';
  static const String emailTaken = 'The email address you entered has been used';

  static const String otpTitle = 'Verify your email';
  static const String resendPrompt = "Didn't receive a code?";
  static const String resendAction = 'Resend';
  static const String invalidCode = 'Invalid code';
  static const String resendSent = 'A new code is on its way.';

  static const String businessDetailsTitle = 'Business details';
  static const String businessNameLabel = 'Business Name';
  static const String businessNamePlaceholder = 'Business Name';
  static const String middleNameLabel = 'Middle Name';
  static const String middleNamePlaceholder = 'Middle Name';
  static const String interestLabel = 'What do you want to do on Zolan?';
  static const String referralLabel = 'How did you hear about Zolan?';
  static const String selectPlaceholder = 'Select';

  static const String detailsTitle = 'Personal details';
  static const String firstNameLabel = 'First Name';
  static const String firstNamePlaceholder = 'First Name';
  static const String lastNameLabel = 'Last Name';
  static const String lastNamePlaceholder = 'Last Name';
  static const String phoneLabel = 'Phone Number';
  static const String phonePlaceholder = 'Phone Number';
  static const String phoneInvalid = 'Enter a valid phone number';
  static const String dialSheetTitle = 'Select country code';

  static const String passwordTitle = 'Create password';
  static const String passwordLabel = 'Password';
  static const String confirmPasswordLabel = 'Confirm Password';
  static const String confirmPasswordPlaceholder = 'Confirm Password';
  static const String passwordMismatch = 'Passwords do not match';
  static const String ruleMinLength = 'Minimum of 8 characters';
  static const String ruleUppercase = 'Uppercase';
  static const String ruleLowercase = 'Lowercase';
  static const String ruleLetter = 'Letter';
  static const String ruleNumber = 'Number';
  static const String ruleSymbol = 'Special characters';
  static const String sentenceUppercase = 'Must include an uppercase letter';
  static const String sentenceLowercase = 'Must include a lowercase letter';
  static const String sentenceLetter = 'Must include a letter';
  static const String sentenceNumber = 'Must include a number';
  static const String sentenceSymbol = 'Must include a symbol (\$?!,% etc)';

  static const String pinTitle = 'Create a new PIN';
  static const String pinSubtitle = 'Create a new 6-digit code';
  static const String pinConfirmTitle = 'Confirm your PIN';
  static const String pinConfirmSubtitle = 'Enter the same pin you just created';
  static const String pinMismatch = 'PINs do not match. Try again.';

  static const String successTitle = 'PIN created successfully';
  static const String successBody = 'Your transaction PIN is ready.';

  static const String notificationsTitle = 'Enable notifications';
  static const String notificationsBody =
      "You'll receive personalised notifications about transactions and account changes";
  static const String notificationsEnable = 'Enable notifications';
  static const String notificationsSkip = 'Skip now';

  static const String accountCreatedTitle = 'Account created successfully';
  static const String startExploring = 'Start exploring';
  static const String accountCreatedBody = 'You have successfully created your account';

  static String otpSubtitle(String email) => 'Enter the 6-digit code that was sent to your $email';

  static String resendCountdown(int seconds) => 'Resend code in ${seconds}s';

  static String dialRowTitle(String country, String dial) => '$country ($dial)';
}
