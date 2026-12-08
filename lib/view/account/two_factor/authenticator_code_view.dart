import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_authenticator_code_entry.dart';
import 'package:zolan/core/copy/two_factor_copy.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_otp_input.dart';
import 'package:zolan/view/auth/widgets/auth_scaffold.dart';
import 'package:zolan/view/auth/widgets/signup_shake.dart';

class AuthenticatorCodeView extends StatefulWidget {
  const AuthenticatorCodeView({super.key, required this.entry, required this.onVerified});

  final ZlAuthenticatorCodeEntry entry;
  final void Function(BuildContext context) onVerified;

  @override
  State<AuthenticatorCodeView> createState() => _AuthenticatorCodeViewState();
}

class _AuthenticatorCodeViewState extends State<AuthenticatorCodeView> {
  static const int _codeLength = 6;

  final TextEditingController _code = TextEditingController();

  ZlAuthenticatorCodeEntry get _entry => widget.entry;

  @override
  void initState() {
    super.initState();
    _entry.clearCodeError();
    _code.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.length != _codeLength) return;
    final isVerified = await _entry.verify(_code.text);
    if (!mounted) return;
    if (isVerified) {
      widget.onVerified(context);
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
          isLoading: _entry.isVerifying.value,
          onPressed: _code.text.length == _codeLength ? _verify : null,
        ),
      ),
      children: [
        Obx(
          () => SignupShake(
            signal: _entry.codeFailures.value,
            child: ZlOtpInput(
              controller: _code,
              error: _entry.codeError.value,
              onChanged: (_) => _entry.clearCodeError(),
              onCompleted: (_) => _verify(),
            ),
          ),
        ),
      ],
    );
  }
}
