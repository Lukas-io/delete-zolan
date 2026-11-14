import 'package:get/get.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/model/account/user_profile.dart';

enum AuthStatus { unknown, onboardingRequired, signedOut, locked, signedIn }

class SessionController extends GetxController {
  SessionController(this._repository);

  final SessionRepository _repository;

  final Rx<AuthStatus> status = AuthStatus.unknown.obs;
  final Rxn<UserProfile> user = Rxn<UserProfile>();

  bool get isSignedIn => status.value == AuthStatus.signedIn;

  bool get isLocked => status.value == AuthStatus.locked;

  Future<void> bootstrap() async {
    final onboarded = await _repository.isOnboarded();
    if (!onboarded) {
      status.value = AuthStatus.onboardingRequired;
      return;
    }
    final restored = await _repository.restoreSession();
    if (restored == null) {
      user.value = null;
      status.value = AuthStatus.signedOut;
      return;
    }
    user.value = restored;
    status.value = AuthStatus.locked;
  }

  Future<void> completeOnboarding() async {
    await _repository.markOnboarded();
    if (status.value == AuthStatus.onboardingRequired ||
        status.value == AuthStatus.unknown) {
      status.value = AuthStatus.signedOut;
    }
  }

  void signedIn(UserProfile profile) {
    user.value = profile;
    status.value = AuthStatus.signedIn;
  }

  void updateUser(UserProfile profile) {
    user.value = profile;
  }

  Future<void> logout() async {
    await _repository.logout();
    user.value = null;
    status.value = AuthStatus.signedOut;
  }

  void lock() {
    if (status.value == AuthStatus.signedIn) status.value = AuthStatus.locked;
  }

  void unlock() {
    if (status.value == AuthStatus.locked) status.value = AuthStatus.signedIn;
  }
}
