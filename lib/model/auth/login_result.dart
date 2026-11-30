import 'package:zolan/model/account/user_profile.dart';

class LoginResult {
  const LoginResult.signedIn(UserProfile this.user)
    : requiresTwoFactor = false,
      challengeId = null,
      resendAvailableIn = 0;

  const LoginResult.challenge({required String this.challengeId, this.resendAvailableIn = 60})
    : requiresTwoFactor = true,
      user = null;

  final bool requiresTwoFactor;
  final String? challengeId;
  final int resendAvailableIn;
  final UserProfile? user;
}
