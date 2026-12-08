import 'dart:async';

import 'package:get/get.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/zl_api_exception.dart';
import 'package:zolan/core/security/zl_pin_login.dart';
import 'package:zolan/core/security/zl_session_hub.dart';
import 'package:zolan/model/account/account_type.dart';
import 'package:zolan/model/account/kyc_state.dart';
import 'package:zolan/model/account/user_profile.dart';

enum AuthStatus { unknown, onboardingRequired, signedOut, locked, signedIn }

class SessionController extends GetxController {
  SessionController(this._repository, this._hub) {
    _hub.register(_teardownName, (_) => _repository.discardLocalSession());
    _endedSubscription = _hub.ended.listen(_onEnded);
  }

  static const String _teardownName = 'session';

  final SessionRepository _repository;
  final ZlSessionHub _hub;
  late final StreamSubscription<ZlSessionEndReason> _endedSubscription;

  final Rx<AuthStatus> status = AuthStatus.unknown.obs;
  final Rxn<UserProfile> user = Rxn<UserProfile>();
  final Rxn<AccountType> accountType = Rxn<AccountType>();
  final Rxn<ZlSessionEndReason> endReason = Rxn<ZlSessionEndReason>();

  String lastIdentifier = '';

  bool get isBusiness => user.value?.isBusiness ?? false;

  AccountType get side => isBusiness ? AccountType.business : AccountType.individual;

  bool get isSignedIn => status.value == AuthStatus.signedIn;

  bool get isLocked => status.value == AuthStatus.locked;

  Future<void> bootstrap() async {
    final onboarded = await _isOnboarded();
    if (!onboarded) {
      status.value = AuthStatus.onboardingRequired;
      return;
    }
    final restored = await _restore();
    if (restored == null) {
      user.value = null;
      status.value = AuthStatus.signedOut;
      return;
    }
    user.value = restored;
    if (await Get.find<ZlPinLogin>().isRequired()) {
      status.value = AuthStatus.locked;
      return;
    }
    await requirePasswordLogin();
  }

  Future<void> requirePasswordLogin() async {
    lastIdentifier = user.value?.email ?? '';
    await end(ZlSessionEndReason.passwordRequired);
    user.value = null;
    status.value = AuthStatus.signedOut;
  }

  Future<bool> _isOnboarded() async {
    try {
      return await _repository.isOnboarded();
    } on Object {
      return true;
    }
  }

  Future<UserProfile?> _restore() async {
    try {
      return await _repository.restoreSession();
    } on Object {
      return null;
    }
  }

  Future<void> completeOnboarding() async {
    await _repository.markOnboarded();
    if (status.value == AuthStatus.onboardingRequired || status.value == AuthStatus.unknown) {
      status.value = AuthStatus.signedOut;
    }
  }

  void signedIn(UserProfile profile) {
    endReason.value = null;
    user.value = profile;
    status.value = AuthStatus.signedIn;
  }

  void updateUser(UserProfile profile) {
    user.value = profile;
  }

  void updateKyc(KycState kyc) {
    final current = user.value;
    if (current == null) return;
    user.value = current.copyWith(kycTier: kyc.tier, kycStatus: kyc.status, kycFlags: kyc.flags);
  }

  Future<void> logout() async {
    await _bestEffort(_repository.logout);
    await end(ZlSessionEndReason.loggedOut);
  }

  Future<void> logoutEverywhere() async {
    await _bestEffort(_repository.logoutEverywhere);
    await end(ZlSessionEndReason.loggedOut);
  }

  Future<void> end(ZlSessionEndReason reason) => _hub.end(reason);

  int get generation => _hub.generation;

  void lock() {
    if (status.value == AuthStatus.signedIn) status.value = AuthStatus.locked;
  }

  void unlock() {
    if (status.value == AuthStatus.locked) status.value = AuthStatus.signedIn;
  }

  Future<void> _bestEffort(Future<void> Function() call) async {
    try {
      await call();
    } on ZlApiException {
      return;
    }
  }

  void _onEnded(ZlSessionEndReason reason) {
    final wasInSession = status.value == AuthStatus.signedIn || status.value == AuthStatus.locked;
    if (!wasInSession) return;
    endReason.value = reason;
    user.value = null;
    status.value = AuthStatus.signedOut;
  }

  @override
  void onClose() {
    unawaited(_endedSubscription.cancel());
    super.onClose();
  }
}
