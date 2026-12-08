import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/common/zl_authenticator_code_entry.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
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
      title: context.strings.twoFactorCodeTitle,
      subtitle: Text(context.strings.twoFactorCodeBody),
      bottom: Obx(
        () => ZlButton(
          label: context.strings.twoFactorContinueLabel,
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
