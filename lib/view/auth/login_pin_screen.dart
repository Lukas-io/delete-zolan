import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/lock_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/router.dart';
import 'package:zolan/core/security/zl_app_lock.dart';
import 'package:zolan/core/security/zl_biometrics.dart';
import 'package:zolan/design/icons/zl_icon.dart';
import 'package:zolan/design/widgets/zl_keypad.dart';
import 'package:zolan/design/widgets/zl_link_text.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class LoginPinScreen extends StatefulWidget {
  const LoginPinScreen({super.key, this.isOverlay = false});

  final bool isOverlay;

  @override
  State<LoginPinScreen> createState() => _LoginPinScreenState();
}

class _LoginPinScreenState extends State<LoginPinScreen> {
  final LockController _controller = Get.find<LockController>();
  final SessionController _session = Get.find<SessionController>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _onFirstFrame());
  }

  Future<void> _onFirstFrame() async {
    ZlAppLock.lockSurfacePainted();
    await _controller.prepareBiometrics();
    if (mounted && _controller.canUseBiometrics.value) await _unlockWithBiometrics();
  }

  Future<void> _verify(String pin) async {
    final isUnlocked = await _controller.verifyPin(pin);
    if (!mounted || !isUnlocked) return;
    _returnToPreviousRoute();
  }

  Future<void> _unlockWithBiometrics() async {
    final isUnlocked = await _controller.unlockWithBiometrics();
    if (!mounted || !isUnlocked) return;
    _returnToPreviousRoute();
  }

  void _returnToPreviousRoute() {
    if (widget.isOverlay) return;
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    ZlNav.go(context, ZolanRouter.returnTarget(from));
  }

  Future<void> _logout() async {
    final isLoggedOut = await _controller.logout();
    if (!mounted || !isLoggedOut) return;
    ZlNav.go(context, AuthRoutes.login);
  }

  String get _firstName {
    final name = _session.user.value?.firstName.trim() ?? '';
    return name.isEmpty ? context.strings.authLoginFallbackName : name;
  }

  Widget _biometricKey() {
    final isFace = _controller.biometricKind != ZlBiometricKind.fingerprint;
    return ZlKeypadKey(
      icon: isFace ? ZlIcons.faceId : ZlIcons.fingerprint,
      semanticLabel: context.strings.lockUnlockWith(_controller.biometricKind.label),
      onTap: _unlockWithBiometrics,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => ZlPinScaffold(
        title: context.strings.authLoginWelcomeBack(_firstName),
        subtitle: context.strings.authLoginPinSubtitle,
        isCentered: true,
        keepsPinOnError: true,
        showsBack: false,
        error: loginFieldText(context.strings, _controller.pinError.value),
        errorSignal: _controller.pinErrorCount.value,
        isLoading: _controller.isVerifyingPin,
        onCompleted: _verify,
        onChanged: _controller.clearPinError,
        // TODO(design): N15 the passcode screen draws a support chat icon top right, signed out users cannot reach support yet
        accessory: ZlTextLink(
          label: context.strings.authLoginPinForgotPassword,
          onTap: () => context.push(AuthRoutes.forgotEmail),
        ),
        keypadLeading: _controller.canUseBiometrics.value ? _biometricKey() : null,
        footer: ZlLinkText(
          text: context.strings.authLoginNotYourAccount,
          link: context.strings.authLoginLogOut,
          onTap: _logout,
        ),
      ),
    );
  }
}
