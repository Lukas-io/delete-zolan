import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/forgot_controller.dart';
import 'package:zolan/controller/auth/lock_controller.dart';
import 'package:zolan/controller/auth/login_controller.dart';
import 'package:zolan/controller/auth/onboarding_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/router.dart';
import 'package:zolan/core/router/zl_flow_scope.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/auth/account_type_screen.dart';
import 'package:zolan/view/auth/widgets/account_entry_sheet.dart';
import 'package:zolan/view/auth/forgot_email_screen.dart';
import 'package:zolan/view/auth/forgot_new_password_screen.dart';
import 'package:zolan/view/auth/forgot_otp_screen.dart';
import 'package:zolan/view/auth/forgot_success_screen.dart';
import 'package:zolan/view/auth/login_code_screen.dart';
import 'package:zolan/view/auth/login_pin_screen.dart';
import 'package:zolan/view/auth/login_screen.dart';
import 'package:zolan/view/auth/onboarding_screen.dart';
import 'package:zolan/view/auth/signup/signup_screen.dart';
import 'package:zolan/view/auth/signup_notifications_screen.dart';
import 'package:zolan/view/auth/signup_success_screen.dart';

class AuthModule implements ZolanModule {
  const AuthModule();

  static ZlFlowRoute<T> _flow<T extends GetxController>(String path, T Function() create, Widget screen) {
    return ZlFlowRoute<T>(path: path, create: (state) => create(), builder: (context, state) => screen);
  }

  static OnboardingController _onboarding() => OnboardingController(Get.find<SessionController>());

  static LoginController _login() => LoginController(Get.find<SessionRepository>(), Get.find<SessionController>());

  static LockController _lock() => LockController(Get.find<SessionRepository>(), Get.find<SessionController>());

  static SignupController _signup() =>
      SignupController(Get.find<SessionRepository>(), Get.find<UserRepository>(), Get.find<SessionController>());

  static ForgotController _forgot() => ForgotController(Get.find<SessionRepository>());

  @override
  List<RouteBase> get routes => [
    _flow(AuthRoutes.onboarding, _onboarding, const OnboardingScreen()),
    ZlRoute(
      path: AuthRoutes.accountType,
      builder: (context, state) => AccountTypeScreen(
        method: state.extra is AccountEntryMethod ? state.extra! as AccountEntryMethod : AccountEntryMethod.email,
      ),
    ),
    _flow(AuthRoutes.login, _login, const LoginScreen()),
    ZlRoute(path: AuthRoutes.loginCode, builder: (context, state) => const LoginCodeScreen()),
    _flow(AuthRoutes.loginPin, _lock, const LoginPinScreen()),
    GoRoute(
      path: AuthRoutes.lock,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) => NoTransitionPage<void>(
        key: state.pageKey,
        name: AuthRoutes.lock,
        child: const ZlFlowScope<LockController>(
          create: _lock,
          child: PopScope(canPop: false, child: LoginPinScreen(isOverlay: true)),
        ),
      ),
    ),
    _flow(AuthRoutes.signup, _signup, const SignupScreen()),
    _flow(AuthRoutes.signupSuccess, _signup, const SignupSuccessScreen()),
    _flow(AuthRoutes.signupNotifications, _signup, const SignupNotificationsScreen()),
    _flow(AuthRoutes.forgotEmail, _forgot, const ForgotEmailScreen()),
    _flow(AuthRoutes.forgotOtp, _forgot, const ForgotOtpScreen()),
    _flow(AuthRoutes.forgotNewPassword, _forgot, const ForgotNewPasswordScreen()),
    _flow(AuthRoutes.forgotSuccess, _forgot, const ForgotSuccessScreen()),
  ];

  @override
  void bind() {}
}
