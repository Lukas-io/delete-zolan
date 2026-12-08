import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/view/auth/signup/signup_step_layout.dart';
import 'package:zolan/view/auth/signup/signup_step_actions.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/view/common/zl_rx_text.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class SignupEmailStep extends StatefulWidget {
  const SignupEmailStep({super.key});

  @override
  State<SignupEmailStep> createState() => _SignupEmailStepState();
}

class _SignupEmailStepState extends State<SignupEmailStep> with SignupStepAction<SignupEmailStep> {
  final SignupController _controller = Get.find<SignupController>();
  late final ZlRxText _email = ZlRxText(_controller.email);
  final FocusNode _focus = FocusNode();

  @override
  SignupStep get actionStep => SignupStep.email;

  @override
  ZlTapCallback get action => _next;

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

  void _next() {
    if (!_controller.canContinueEmail) return;
    _controller.goNext();
  }

  @override
  Widget build(BuildContext context) {
    return SignupStepLayout(
      title: context.strings.authSignupEmailTitle,
      children: [
        Obx(
          () => ZlTextField(
            label: context.strings.authSignupEmailLabel,
            placeholder: context.strings.authSignupEmailPlaceholder,
            controller: _email.controller,
            focusNode: _focus,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            error: signupFieldText(context.strings, _controller.emailError),
            onChanged: _controller.setEmail,
            onSubmitted: (_) => _next(),
          ),
        ),
      ],
    );
  }
}
