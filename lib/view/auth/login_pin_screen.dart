import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/login_controller.dart';
import 'package:zolan/core/copy/auth_login_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/core/router/home_routes.dart';
import 'package:zolan/design/widgets/zl_link_text.dart';
import 'package:zolan/design/widgets/zl_pin_scaffold.dart';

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
      () => ZlPinScaffold(
        title: AuthLoginCopy.welcomeBack(_controller.firstName),
        subtitle: AuthLoginCopy.pinSubtitle,
        isCentered: true,
        keepsPinOnError: true,
        showsBack: false,
        error: _controller.pinError.value,
        errorSignal: _controller.pinErrorCount.value,
        isLoading: _controller.isVerifyingPin,
        onCompleted: _verify,
        onChanged: _controller.clearPinError,
        accessory: ZlTextLink(label: AuthLoginCopy.pinForgotPassword, onTap: () => context.push(AuthRoutes.forgotEmail)),
        footer: ZlLinkText(text: AuthLoginCopy.notYourAccount, link: AuthLoginCopy.logOut, onTap: _logout),
      ),
    );
  }
}
