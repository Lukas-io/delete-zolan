import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/login_controller.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/view/auth/widgets/login_pin_view.dart';

class LoginPinScreen extends StatefulWidget {
  const LoginPinScreen({super.key});

  @override
  State<LoginPinScreen> createState() => _LoginPinScreenState();
}

class _LoginPinScreenState extends State<LoginPinScreen> {
  final LoginController _controller = Get.find<LoginController>();

  @override
  void initState() {
    super.initState();
    _controller.reset();
  }

  Future<void> _verify(String pin) async {
    final isUnlocked = await _controller.verifyPin(pin);
    if (!mounted || !isUnlocked) return;
    context.go(HomeRoutes.home);
  }

  Future<void> _logout() async {
    final isLoggedOut = await _controller.logout();
    if (!mounted || !isLoggedOut) return;
    context.go(AuthRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => LoginPinView(
        name: _controller.firstName,
        errorText: _controller.pinError.value,
        errorCount: _controller.pinErrorCount.value,
        isLoading: _controller.isVerifyingPin,
        onCompleted: _verify,
        onChanged: _controller.clearPinError,
        onForgot: () => context.push(AuthRoutes.forgotEmail),
        onLogout: _logout,
      ),
    );
  }
}
