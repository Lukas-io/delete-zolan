import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/session_controller.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/motion/zl_motion.dart';
import 'package:zolan/design/theme/zl_context.dart';
import 'package:zolan/design/theme/zl_theme.dart';
import 'package:zolan/core/router/zl_nav.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  static const Duration minimumShow = Duration(milliseconds: 400);
  static const double logoWidth = 140;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    final session = Get.find<SessionController>();
    await Future.wait([session.bootstrap(), Future<void>.delayed(SplashScreen.minimumShow)]);
    if (!mounted) return;
    ZlNav.go(context, switch (session.status.value) {
      AuthStatus.onboardingRequired || AuthStatus.unknown => AuthRoutes.onboarding,
      AuthStatus.signedOut => AuthRoutes.login,
      AuthStatus.locked => AuthRoutes.loginPin,
      AuthStatus.signedIn => HomeRoutes.home,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: ZlTheme.systemUi(Brightness.dark),
      child: Scaffold(
        backgroundColor: context.colors.brand,
        body: Center(
          child: Image.asset('assets/images/brand/zolan_logo_white.png', width: SplashScreen.logoWidth)
              .splashEnter(context),
        ),
      ),
    );
  }
}

extension on Widget {
  Widget splashEnter(BuildContext context) {
    if (context.reducesMotion) return this;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: ZlMotion.enter,
      curve: ZlMotion.springSmooth,
      builder: (context, value, child) =>
          Opacity(opacity: value, child: Transform.scale(scale: 0.92 + 0.08 * value, child: child)),
      child: this,
    );
  }
}
