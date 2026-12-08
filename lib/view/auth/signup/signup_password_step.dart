import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:zolan/controller/auth/signup_controller.dart';
import 'package:zolan/design/theme/zl_metrics.dart';
import 'package:zolan/design/widgets/zl_async_tap.dart';
import 'package:zolan/design/widgets/zl_text_field.dart';
import 'package:zolan/model/auth/signup_step.dart';
import 'package:zolan/model/common/load_state.dart';
import 'package:zolan/view/auth/signup/signup_step_layout.dart';
import 'package:zolan/view/auth/signup/signup_step_actions.dart';
import 'package:zolan/view/auth/widgets/signup_password_rules.dart';
import 'package:zolan/view/common/zl_field_failure_text.dart';
import 'package:zolan/view/common/zl_rx_text.dart';
import 'package:zolan/core/l10n/zl_strings_context.dart';

class SignupPasswordStep extends StatefulWidget {
  const SignupPasswordStep({super.key});

  @override
  State<SignupPasswordStep> createState() => _SignupPasswordStepState();
}

class _SignupPasswordStepState extends State<SignupPasswordStep> with SignupStepAction<SignupPasswordStep> {
  final SignupController _controller = Get.find<SignupController>();
  late final ZlRxText _password = ZlRxText(_controller.password);
  late final ZlRxText _confirm = ZlRxText(_controller.confirmPassword);
  final FocusNode _confirmFocus = FocusNode();

  @override
  SignupStep get actionStep => SignupStep.password;

  @override
  ZlTapCallback get action => _submit;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_controller.canContinuePassword || _controller.signUpState.value == LoadState.loading) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final isCreated = await _controller.createAccount();
    if (!mounted) return;
    if (isCreated) {
      TextInput.finishAutofillContext();
      _controller.goNext();
      return;
    }
    if (_controller.emailServerError.value != null) _controller.goTo(SignupStep.email);
  }

  @override
  Widget build(BuildContext context) {
    return SignupStepLayout(
      title: context.strings.authSignupPasswordTitle,
      subtitle: context.strings.authSignupSupporting,
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZlPasswordField(
                label: context.strings.authSignupPasswordLabel,
                placeholder: context.strings.commonPasswordPlaceholder,
                controller: _password.controller,
                autofocus: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onChanged: (value) {
                  _controller.password.value = value;
                  _controller.passwordServerError.value = null;
                },
                onSubmitted: (_) => _confirmFocus.requestFocus(),
              ),
              const SizedBox(height: ZlSpace.field),
              Obx(
                () => ZlPasswordField(
                  label: context.strings.authSignupConfirmPasswordLabel,
                  placeholder: context.strings.authSignupConfirmPasswordPlaceholder,
                  controller: _confirm.controller,
                  focusNode: _confirmFocus,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                  error: signupFieldText(
                    context.strings,
                    _controller.confirmPasswordError ?? _controller.passwordServerError.value,
                  ),
                  onChanged: (value) {
                    _controller.confirmPassword.value = value;
                    _controller.passwordServerError.value = null;
                  },
                  onSubmitted: (_) => _submit(),
                ),
              ),
            ],
          ),
        ),
        Obx(() {
          final rules = _controller.passwordRules;
          return SignupPasswordRules(
            rules: rules,
            isList: _controller.isBusiness,
            metRules: {
              for (final rule in rules)
                if (_controller.isRuleMet(rule)) rule,
            },
          );
        }),
      ],
    );
  }
}
