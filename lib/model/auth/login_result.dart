import 'package:zolan/model/account/user_profile.dart';

enum LoginChallengeMethod { email, authenticator }

class LoginResult {
  const LoginResult.signedIn(UserProfile this.user)
    : requiresTwoFactor = false,
      challengeId = null,
      method = null,
      resendAvailableIn = 0;

  const LoginResult.challenge({
    required String this.challengeId,
    this.method = LoginChallengeMethod.email,
    this.resendAvailableIn = 60,
  }) : requiresTwoFactor = true,
       user = null;

  final bool requiresTwoFactor;
  final LoginChallengeMethod? method;
  final String? challengeId;
  final int resendAvailableIn;
  final UserProfile? user;
}
