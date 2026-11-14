import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/core/copy/auth_signup_copy.dart';
import 'package:zolan/core/router/auth_routes.dart';
import 'package:zolan/design/widgets/zl_button.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/view/auth/widgets/signup_scaffold.dart';

class SignupEmailScreen extends StatefulWidget {
  const SignupEmailScreen({super.key});

  @override
  State<SignupEmailScreen> createState() => _SignupEmailScreenState();
}

class _SignupEmailScreenState extends State<SignupEmailScreen> {
  final SignupController _controller = Get.find<SignupController>();
  late final TextEditingController _email = TextEditingController(text: _controller.email.value);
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

  void _next() {
    if (!_controller.canContinueEmail) return;
    context.push(AuthRoutes.signupOtp);
  }

  @override
  Widget build(BuildContext context) {
    return SignupScaffold(
      step: SignupStep.email,
      title: AuthSignupCopy.emailTitle,
      bottom: Obx(
        () => ZlButton(
          label: AuthSignupCopy.continueLabel,
          onPressed: _controller.canContinueEmail ? _next : null,
        ),
      ),
      children: [
        Obx(
          () => ZlTextField(
            label: AuthSignupCopy.emailLabel,
            placeholder: AuthSignupCopy.emailPlaceholder,
            controller: _email,
            focusNode: _focus,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            error: _controller.emailError,
            onChanged: _controller.setEmail,
            onSubmitted: (_) => _next(),
          ),
        ),
      ],
    );
  }
}
