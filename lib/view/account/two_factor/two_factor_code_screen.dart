import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/account/two_factor_controller.dart';
import 'package:zolan/core/copy/two_factor_copy.dart';
import 'package:zolan/core/router/account_routes.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/view/auth/widgets/auth_scaffold.dart';
import 'package:zolan/view/auth/widgets/signup_shake.dart';

class TwoFactorCodeScreen extends StatefulWidget {
  const TwoFactorCodeScreen({super.key});

  @override
  State<TwoFactorCodeScreen> createState() => _TwoFactorCodeScreenState();
}

class _TwoFactorCodeScreenState extends State<TwoFactorCodeScreen> {
  static const int _codeLength = 6;

  final TwoFactorController _controller = Get.find<TwoFactorController>();
  final TextEditingController _code = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.clearCodeError();
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.length != _codeLength) return;
    final isVerified = await _controller.verify(_code.text);
    if (!mounted) return;
    if (isVerified) {
      context.pushReplacement(AccountRoutes.twoFactorDone);
      return;
    }
    _code.clear();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: TwoFactorCopy.codeTitle,
      subtitle: const Text(TwoFactorCopy.codeBody),
      bottom: Obx(
        () => ZlButton(
          label: TwoFactorCopy.continueLabel,
          isLoading: _controller.isVerifying.value,
          onPressed: _code.text.length == _codeLength ? _verify : null,
        ),
      ),
      children: [
        Obx(
          () => SignupShake(
            signal: _controller.codeFailures.value,
            child: ZlOtpInput(
              controller: _code,
              error: _controller.codeError.value,
              onChanged: (_) => _controller.clearCodeError(),
              onCompleted: (_) => _verify(),
            ),
          ),
        ),
      ],
    );
  }
}
