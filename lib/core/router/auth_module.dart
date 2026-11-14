import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/forgot_controller.dart';
import 'package:zolan/controller/auth/login_controller.dart';
import 'package:zolan/controller/auth/onboarding_controller.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/data/session_repository.dart';
import 'package:zolan/core/data/user_repository.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/router.dart';
import 'package:zolan/core/router/zl_nav.dart';
import 'package:zolan/core/router/zolan_module.dart';
import 'package:zolan/view/auth/forgot_email_screen.dart';
import 'package:zolan/view/auth/forgot_new_password_screen.dart';
import 'package:zolan/view/auth/forgot_otp_screen.dart';
import 'package:zolan/view/auth/forgot_success_screen.dart';
import 'package:zolan/view/auth/login_pin_screen.dart';
import 'package:zolan/view/auth/login_screen.dart';
import 'package:zolan/view/auth/onboarding_screen.dart';
import 'package:zolan/view/auth/signup_details_screen.dart';
import 'package:zolan/view/auth/signup_email_screen.dart';
import 'package:zolan/view/auth/signup_otp_screen.dart';
import 'package:zolan/view/auth/signup_password_screen.dart';
import 'package:zolan/view/auth/signup_phone_screen.dart';
import 'package:zolan/view/auth/signup_pin_confirm_screen.dart';
import 'package:zolan/view/auth/signup_pin_screen.dart';
import 'package:zolan/view/auth/signup_success_screen.dart';
import 'package:zolan/view/auth/splash_screen.dart';

class AuthModule implements ZolanModule {
  const AuthModule();

  @override
  List<RouteBase> get routes => [
    ZlRoute(path: AuthRoutes.splash, builder: (context, state) => const SplashScreen()),
    ZlRoute(path: AuthRoutes.onboarding, builder: (context, state) => const OnboardingScreen()),
    ZlRoute(path: AuthRoutes.login, builder: (context, state) => const LoginScreen()),
    ZlRoute(path: AuthRoutes.loginPin, builder: (context, state) => const LoginPinScreen()),
    GoRoute(
      path: AuthRoutes.lock,
      parentNavigatorKey: rootNavigatorKey,
      pageBuilder: (context, state) => NoTransitionPage<void>(
        key: state.pageKey,
        name: AuthRoutes.lock,
        child: const PopScope(canPop: false, child: LoginPinScreen(isOverlay: true)),
      ),
    ),
    ZlRoute(path: AuthRoutes.signupDetails, builder: (context, state) => const SignupDetailsScreen()),
    ZlRoute(path: AuthRoutes.signupPhone, builder: (context, state) => const SignupPhoneScreen()),
    ZlRoute(path: AuthRoutes.signupEmail, builder: (context, state) => const SignupEmailScreen()),
    ZlRoute(path: AuthRoutes.signupOtp, builder: (context, state) => const SignupOtpScreen()),
    ZlRoute(path: AuthRoutes.signupPassword, builder: (context, state) => const SignupPasswordScreen()),
    ZlRoute(path: AuthRoutes.signupPin, builder: (context, state) => const SignupPinScreen()),
    ZlRoute(path: AuthRoutes.signupPinConfirm, builder: (context, state) => const SignupPinConfirmScreen()),
    ZlRoute(path: AuthRoutes.signupSuccess, builder: (context, state) => const SignupSuccessScreen()),
    ZlRoute(path: AuthRoutes.forgotEmail, builder: (context, state) => const ForgotEmailScreen()),
    ZlRoute(path: AuthRoutes.forgotOtp, builder: (context, state) => const ForgotOtpScreen()),
    ZlRoute(path: AuthRoutes.forgotNewPassword, builder: (context, state) => const ForgotNewPasswordScreen()),
    ZlRoute(path: AuthRoutes.forgotSuccess, builder: (context, state) => const ForgotSuccessScreen()),
  ];

  @override
  void bind() {
    final session = Get.find<SessionController>();
    final sessions = Get.find<SessionRepository>();
    final users = Get.find<UserRepository>();
    Get.lazyPut(() => OnboardingController(session), fenix: true);
    Get.lazyPut(() => LoginController(sessions, session), fenix: true);
    Get.lazyPut(() => SignupController(sessions, users, session), fenix: true);
    Get.lazyPut(() => ForgotController(sessions), fenix: true);
  }
}
