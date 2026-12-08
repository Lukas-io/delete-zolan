import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/forgot_controller.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/auth/widgets/auth_scaffold.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/view/common/zl_rx_text.dart';

class ForgotEmailScreen extends StatefulWidget {
  const ForgotEmailScreen({super.key});

  @override
  State<ForgotEmailScreen> createState() => _ForgotEmailScreenState();
}

class _ForgotEmailScreenState extends State<ForgotEmailScreen> {
  final ForgotController _controller = Get.find<ForgotController>();
  late final ZlRxText _email = ZlRxText(_controller.email);
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_touchOnBlur);
  }

  @override
  void dispose() {
    _focus.removeListener(_touchOnBlur);
    _focus.dispose();
    _email.dispose();
    super.dispose();
  }

  void _touchOnBlur() {
    if (!_focus.hasFocus) _controller.touchEmail();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final sent = await _controller.requestCode();
    if (!mounted || !sent) return;
    await context.push(AuthRoutes.forgotOtp);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: context.strings.authForgotEmailTitle,
      subtitle: Text(context.strings.authForgotEmailSubtitle),
      bottom: Obx(
        () => ZlButton(
          label: context.strings.authForgotRequestOtp,
          isLoading: _controller.requestState.value == LoadState.loading,
          onPressed: _controller.canRequest ? _submit : null,
        ),
      ),
      children: [
        Obx(
          () => ZlTextField(
            label: context.strings.authForgotEmailLabel,
            placeholder: context.strings.authForgotEmailPlaceholder,
            controller: _email.controller,
            focusNode: _focus,
            error: forgotFieldText(context.strings, _controller.emailError),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            autofocus: true,
            onChanged: _controller.setEmail,
            onSubmitted: (_) => _controller.canRequest ? _submit() : null,
          ),
        ),
      ],
    );
  }
}
