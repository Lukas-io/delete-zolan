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
    GoRoute(path: AuthRoutes.splash, builder: (context, state) => const SplashScreen()),
    GoRoute(path: AuthRoutes.onboarding, builder: (context, state) => const OnboardingScreen()),
    GoRoute(path: AuthRoutes.login, builder: (context, state) => const LoginScreen()),
    GoRoute(path: AuthRoutes.loginPin, builder: (context, state) => const LoginPinScreen()),
    GoRoute(path: AuthRoutes.signupDetails, builder: (context, state) => const SignupDetailsScreen()),
    GoRoute(path: AuthRoutes.signupPhone, builder: (context, state) => const SignupPhoneScreen()),
    GoRoute(path: AuthRoutes.signupEmail, builder: (context, state) => const SignupEmailScreen()),
    GoRoute(path: AuthRoutes.signupOtp, builder: (context, state) => const SignupOtpScreen()),
    GoRoute(path: AuthRoutes.signupPassword, builder: (context, state) => const SignupPasswordScreen()),
    GoRoute(path: AuthRoutes.signupPin, builder: (context, state) => const SignupPinScreen()),
    GoRoute(path: AuthRoutes.signupPinConfirm, builder: (context, state) => const SignupPinConfirmScreen()),
    GoRoute(path: AuthRoutes.signupSuccess, builder: (context, state) => const SignupSuccessScreen()),
    GoRoute(path: AuthRoutes.forgotEmail, builder: (context, state) => const ForgotEmailScreen()),
    GoRoute(path: AuthRoutes.forgotOtp, builder: (context, state) => const ForgotOtpScreen()),
    GoRoute(path: AuthRoutes.forgotNewPassword, builder: (context, state) => const ForgotNewPasswordScreen()),
    GoRoute(path: AuthRoutes.forgotSuccess, builder: (context, state) => const ForgotSuccessScreen()),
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
